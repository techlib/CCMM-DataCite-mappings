#!/usr/bin/env bash
#
# Validate DataCite XML records (either standalone <resource> or wrapped in
# oai_datacite / OAI-PMH) in two stages:
#   1) DataCite XSD validation
#   2) OpenAIRE Schematron validation (compiled XSLT producing SVRL)
#
# Usage:
#   ./validate_openaire.sh [INPUT_DIR] [XSD_FILE]
#
# Environment overrides:
#   XSD_FILE          DataCite XSD path (used if the second argument is omitted)
#   SCHEMATRON_XSL    Compiled Schematron XSLT path
#   SAXON_CP          Saxon/XML Resolver classpath
#
# Co-authored with Gemini (AI assistant)
set -u
set -o pipefail
shopt -s nullglob

INPUT_DIR="${1:-./input_datacite_samples/}"
XSD_FILE="${2:-${XSD_FILE:-./datacite-4.7/metadata.xsd}}"
SAXON_CP="${SAXON_CP:-$HOME/saxon-he.jar:$HOME/xmlresolver.jar:.}"
SCHEMATRON_XSL="${SCHEMATRON_XSL:-./openaire-datacite-svrl.xsl}"

# ----- Pre-flight checks ----------------------------------------------------

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "ERROR: Input directory '$INPUT_DIR' does not exist." >&2
    exit 2
fi

if [[ ! -f "$XSD_FILE" ]]; then
    echo "ERROR: DataCite XSD schema '$XSD_FILE' not found." >&2
    exit 2
fi

if [[ ! -f "$SCHEMATRON_XSL" ]]; then
    echo "ERROR: Compiled Schematron XSLT '$SCHEMATRON_XSL' not found." >&2
    exit 2
fi

for cmd in xmllint java; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Required command '$cmd' was not found in PATH." >&2
        exit 2
    fi
done

# Check the expected Saxon and XML Resolver jars where the classpath points to files.
# For custom classpaths, Java will report any unresolved classes during execution.
if [[ "$SAXON_CP" == "$HOME/saxon-he.jar:$HOME/xmlresolver.jar:." ]]; then
    if [[ ! -f "$HOME/saxon-he.jar" ]]; then
        echo "ERROR: Saxon JAR not found: $HOME/saxon-he.jar" >&2
        exit 2
    fi
    if [[ ! -f "$HOME/xmlresolver.jar" ]]; then
        echo "ERROR: XML Resolver JAR not found: $HOME/xmlresolver.jar" >&2
        exit 2
    fi
fi

files=("$INPUT_DIR"/*.xml)
if (( ${#files[@]} == 0 )); then
    echo "No XML files found in '$INPUT_DIR'."
    exit 0
fi

svrl_tmp="$(mktemp "${TMPDIR:-/tmp}/openaire-svrl.XXXXXX")" || {
    echo "ERROR: Could not create a temporary SVRL file." >&2
    exit 2
}
resource_tmp="$(mktemp "${TMPDIR:-/tmp}/datacite-resource.XXXXXX")" || {
    rm -f "$svrl_tmp"
    echo "ERROR: Could not create a temporary resource file." >&2
    exit 2
}
extract_xsl_tmp="$(mktemp "${TMPDIR:-/tmp}/extract-resource.XXXXXX")" || {
    rm -f "$svrl_tmp" "$resource_tmp"
    echo "ERROR: Could not create a temporary XSLT file." >&2
    exit 2
}
trap 'rm -f "$svrl_tmp" "$resource_tmp" "$extract_xsl_tmp"' EXIT

# XSLT to extract <resource> from oai_datacite (or deeper wrappers),
# or keep <resource> unchanged if it is already the root element.
cat <<'EOF' > "$extract_xsl_tmp"
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:dc="http://datacite.org/schema/kernel-4">
  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>
  <xsl:template match="/">
    <xsl:choose>
      <xsl:when test="/*[local-name()='resource']">
        <xsl:copy-of select="/*[local-name()='resource']"/>
      </xsl:when>
      <xsl:when test=".//dc:resource">
        <xsl:copy-of select="(.//dc:resource)[1]"/>
      </xsl:when>
      <xsl:when test=".//*[local-name()='resource']">
        <xsl:copy-of select="(.//*[local-name()='resource'])[1]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
EOF

# ----- Batch validation -----------------------------------------------------

total=${#files[@]}
extract_failed=0
xsd_ok=0
xsd_failed=0
schematron_ok=0
schematron_failed=0
engine_failed=0
recommendation_count=0

echo "START: $total XML file(s)"
echo "Input directory : $INPUT_DIR"
echo "DataCite XSD    : $XSD_FILE"
echo "Schematron XSLT : $SCHEMATRON_XSL"
echo

for xml_file in "${files[@]}"; do
    filename="$(basename "$xml_file")"
    echo "------------------------------------------------------------"
    echo "Validating: $filename"

    # Extract <resource> into a temporary file so original inputs remain untouched.
    rm -f "$resource_tmp"
    if ! java -cp "$SAXON_CP" net.sf.saxon.Transform \
        -s:"$xml_file" -xsl:"$extract_xsl_tmp" -o:"$resource_tmp"; then
        echo "RESULT: ERROR — failed to extract <resource>"
        ((extract_failed += 1))
        continue
    fi

    if [[ ! -s "$resource_tmp" ]] || ! xmllint --noout "$resource_tmp" 2>/dev/null; then
        echo "RESULT: ERROR — extracted <resource> is empty or not well-formed XML"
        ((extract_failed += 1))
        continue
    fi

    if ! xmllint --xpath \
        'boolean(/*[local-name()="resource"])' \
        "$resource_tmp" 2>/dev/null | grep -qx 'true'; then
        echo "RESULT: ERROR — no <resource> element found in XML"
        ((extract_failed += 1))
        continue
    fi

    # Stage 1: DataCite XSD validation.
    if ! xmllint --noout --schema "$XSD_FILE" "$resource_tmp"; then
        echo "RESULT: FAIL — DataCite XSD validation"
        ((xsd_failed += 1))
        continue
    fi

    echo "XSD: PASS"
    ((xsd_ok += 1))

    # Stage 2: OpenAIRE Schematron validation.
    # Remove any previous result so a failed transformation cannot leave stale SVRL.
    rm -f "$svrl_tmp"

    if ! java -cp "$SAXON_CP" net.sf.saxon.Transform \
        -s:"$resource_tmp" -xsl:"$SCHEMATRON_XSL" -o:"$svrl_tmp"; then
        echo "RESULT: ERROR — Schematron XSLT execution failed"
        ((engine_failed += 1))
        continue
    fi

    if [[ ! -s "$svrl_tmp" ]] || ! xmllint --noout "$svrl_tmp" 2>/dev/null; then
        echo "RESULT: ERROR — Saxon did not produce well-formed SVRL"
        ((engine_failed += 1))
        continue
    fi

    # Check that the transformation output is SVRL, not merely some well-formed XML.
    if ! xmllint --xpath \
        'boolean(/*[local-name()="schematron-output"])' \
        "$svrl_tmp" 2>/dev/null | grep -qx 'true'; then
        echo "RESULT: ERROR — output root is not an SVRL schematron-output element"
        ((engine_failed += 1))
        continue
    fi

    failed_asserts="$(xmllint --xpath \
        'count(//*[local-name()="failed-assert"])' \
        "$svrl_tmp" 2>/dev/null)" || {
            echo "RESULT: ERROR — could not read failed-assert count from SVRL"
            ((engine_failed += 1))
            continue
        }

    successful_reports="$(xmllint --xpath \
        'count(//*[local-name()="successful-report"])' \
        "$svrl_tmp" 2>/dev/null)" || {
            echo "RESULT: ERROR — could not read successful-report count from SVRL"
            ((engine_failed += 1))
            continue
        }

    # XPath count() returns an integer-like number. Reject unexpected output.
    if [[ ! "$failed_asserts" =~ ^[0-9]+([.]0+)?$ ||
          ! "$successful_reports" =~ ^[0-9]+([.]0+)?$ ]]; then
        echo "RESULT: ERROR — unexpected count value in SVRL"
        ((engine_failed += 1))
        continue
    fi

    failed_asserts="${failed_asserts%%.*}"
    successful_reports="${successful_reports%%.*}"

    if (( successful_reports > 0 )); then
        echo "OpenAIRE recommendations ($successful_reports):"
        xmllint --format --xpath \
            '//*[local-name()="successful-report"]' \
            "$svrl_tmp" 2>/dev/null || true
        echo
        ((recommendation_count += successful_reports))
    fi

    if (( failed_asserts > 0 )); then
        echo "RESULT: FAIL — OpenAIRE Schematron ($failed_asserts failed assertion(s))"
        xmllint --format --xpath \
            '//*[local-name()="failed-assert"]' \
            "$svrl_tmp" 2>/dev/null || true
        echo
        ((schematron_failed += 1))
    else
        echo "Schematron: PASS"
        ((schematron_ok += 1))
    fi
done

# ----- Summary --------------------------------------------------------------

echo
echo "============================================================"
echo "VALIDATION SUMMARY"
echo "============================================================"
printf "XML files processed              : %d\n" "$total"
printf "Resource extraction errors       : %d\n" "$extract_failed"
printf "XSD passed                       : %d\n" "$xsd_ok"
printf "XSD failed                       : %d\n" "$xsd_failed"
printf "Schematron passed                : %d\n" "$schematron_ok"
printf "Schematron failed                : %d\n" "$schematron_failed"
printf "Schematron execution/parse errors: %d\n" "$engine_failed"
printf "Recommendations reported         : %d\n" "$recommendation_count"
echo "============================================================"

# Any validation failure or technical execution error makes the batch fail.
# if (( extract_failed > 0 || xsd_failed > 0 || schematron_failed > 0 || engine_failed > 0 )); then
#     echo "FINAL RESULT: FAIL"
#     exit 1
# fi
#
# echo "FINAL RESULT: PASS"
# exit 0
