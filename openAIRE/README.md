# OpenAIRE Schematron Validation for DataCite XML

This repository provides an OpenAIRE Schematron schema ([openaire-datacite.sch](openaire-datacite.sch)), its compiled XSLT stylesheet ([openaire-datacite-svrl.xsl](openaire-datacite-svrl.xsl)), and a batch validation runner ([validate_openaire.sh](validate_openaire.sh)) for validating DataCite Kernel 4 XML metadata records against the **OpenAIRE Guidelines** application profile. The rules are based on the [OpenAIRE Guidelines for Data Archive Managers based on DataCite Metadata Kernel](https://github.com/openaire/guidelines-data-archives/).

## Validation Workflow

The included validation script ([validate_openaire.sh](validate_openaire.sh)) executes a pipeline over a directory of XML files (supporting both standalone `<resource>` documents and records wrapped in `oai_datacite` / OAI-PMH envelopes) and outputs a detailed validation summary:

0. **Resource Extraction:** Extracts the DataCite `<resource>` element into a temporary file so wrapped OAI-PMH records can be validated without modifying the source files.
1. **DataCite XSD Validation:** Validates the extracted `<resource>` against the DataCite XSD schema (default: `./datacite-4.7/metadata.xsd`) using `xmllint`. Standard DataCite controlled vocabularies (such as `dateType`, `contributorType`, `relatedIdentifierType`, and `relationType`) are checked at this stage.
2. **OpenAIRE Schematron Validation:** Runs the compiled XSLT 2.0 Schematron (`openaire-datacite-svrl.xsl`) via Saxon to produce an SVRL report enforcing OpenAIRE-specific cardinality, cross-field constraints, and external vocabulary requirements (e.g., COAR Access Rights).
3. **Reporting & Exit Status:** Prints any `<successful-report>` recommendations and `<failed-assert>` errors per file, followed by an overall batch summary. Exits with status `0` only if all records pass without extraction, XSD, or Schematron errors (`1` otherwise).

> **Note:** Validation runs offline: COAR URI formats and OpenAIRE Access Rights are checked locally without querying external vocabulary services.

## Usage

### Prerequisites

* `bash`
* `xmllint` (from `libxml2-utils`)
* `java` with **Saxon-HE** and **XML Resolver** JARs (default expected paths: `$HOME/saxon-he.jar` and `$HOME/xmlresolver.jar`)
* DataCite Kernel 4 XSD schema files (default expected path: `./datacite-4.7/metadata.xsd`)

### Running the Validator

```bash
# Run with default paths (./input_datacite_samples/ and ./datacite-4.7/metadata.xsd)
./validate_openaire.sh

# Specify custom input directory and DataCite XSD schema
./validate_openaire.sh /path/to/xml_dir /path/to/metadata.xsd
```

You can override default paths via environment variables:

```bash
XSD_FILE=./datacite-4.7/metadata.xsd \
SCHEMATRON_XSL=./openaire-datacite-svrl.xsl \
SAXON_CP="$HOME/saxon-he.jar:$HOME/xmlresolver.jar:." \
./validate_openaire.sh ./my_records/
```

## Example Validation Runs & Sample Reports

The repository includes two sample XML datasets along with their full validation outputs so you can inspect how passing records, soft recommendations (`<svrl:successful-report>`), and hard failures (`<svrl:failed-assert>`) are reported:

* [output-datacite](./output_datacite/) (`4` XML files): Full validation report saved in [output_datacite.txt](output-datacite.txt):
  
  ```bash
  ./validate_openaire.sh ./output_datacite > output-datacite.txt
  ```
  
  - XSD passed: 4
  - XSD failed: 0
  
  - Schematron passed: 4 
  - Schematron failed: 0

* [nma-openaire](./nma-openaire/) (`7` XML files): Full validation report saved in [nma-openaire.txt](nma-openaire.txt) (demonstrates both passing records and Schematron date-format assertion failures alongside recommendations):

  ```bash
  ./validate_openaire.sh ./nma-openaire > nma-openaire.txt
  ```

  - XSD passed: 7
  - XSD failed: 0
  
  - Schematron passed: 7
  - Schematron failed: 0


## Validation Rules Overview

**Declared Namespaces:**

| Prefix  | Namespace URI                                |
| :------ | :------------------------------------------- |
| `dc`    | `http://datacite.org/schema/kernel-4`        |
| `oaire` | `http://namespace.openaire.eu/schema/oaire/` |
| `xml`   | `http://www.w3.org/XML/1998/namespace`       |

The schema is organized into two validation patterns:

1. `openaire-mandatory-m-ma`: Hard failures (`<assert>`) for **Mandatory (M)** and **Mandatory if Applicable (MA)** constraints.
2. `openaire-recommended-r`: Soft warnings (`<report>`) for **Recommended (R)** fields and conditional **MA** best practices.


### 1. Mandatory & Mandatory if Applicable (M / MA) Rules

#### Record-Level Rules (`/dc:resource`)

* **Identifier (`[M]`):** Requires at least one non-empty `dc:identifier` with a non-empty `@identifierType` attribute.
* **Creator (`[M]`):** Requires at least one non-empty `dc:creators/dc:creator/dc:creatorName`.
* **Title (`[M]`):** Requires at least one non-empty `dc:titles/dc:title`.
* **Resource Type (`[M]`):** Requires **exactly one** `dc:resourceType` element with `@resourceTypeGeneral` set to `literature`, `dataset`, `software`, or `other` (case-insensitive).
* **Publication Year (`[M]`):** Requires `dc:publicationYear` formatted as a 4-digit year (`YYYY`).
* **Date (`[M]`):** Requires at least one non-empty `dc:dates/dc:date` with a non-empty `@dateType` attribute (accepts both single dates and slash-separated date ranges).

#### Element-Level Rules (Enforced When Present)

* **Creator Affiliation (`/dc:resource/dc:creators/dc:creator/dc:affiliation`):** If `@affiliationIdentifier` is present, `@affiliationIdentifierScheme` must also be non-empty (`[MA]`).
* **Rights (`[MA]`):** When a `dc:rights` element is present, requires non-empty text content or a non-empty `@rightsURI`. (COAR Access Rights vocabulary/cardinality is not hard-enforced, only reported as a recommendation.)
- **Rights Identifier Scheme** ([MA]):
  - Restricts `@rightsIdentifierScheme` on `dc:rights` to `SPDX` or `COAR` when present.
  - Ensures `@schemeURI` on `dc:rights` is not empty when present.
* **Publisher (`/dc:resource/dc:publisher`):** Must not be empty when present (`[MA]`).
* **Subject (`/dc:resource/dc:subjects/dc:subject`):** Must not be empty when present (`[MA]`).
* **Description (`/dc:resource/dc:descriptions/dc:description`):** Must be non-empty and specify a non-empty `@descriptionType` attribute (`[MA]`).
* **Language (`/dc:resource/dc:language`):** Must not be empty when present (`[MA]`).
* **Contributor (`/dc:resource/dc:contributors/dc:contributor`):**
  * When present, must specify a non-empty `@contributorType` and a non-empty `dc:contributorName` (`[MA]`).
  * Every `dc:nameIdentifier` must be non-empty and specify `@nameIdentifierScheme` (`[M]`).
  * Any `dc:affiliation` carrying `@affiliationIdentifier` must also specify `@affiliationIdentifierScheme` (`[MA]`).
* **Alternate Identifier (`/dc:resource/dc:alternateIdentifiers/dc:alternateIdentifier`):** Must be non-empty and specify `@alternateIdentifierType` (`[MA]`).
* **Related Identifier (`/dc:resource/dc:relatedIdentifiers/dc:relatedIdentifier`):**
  * Must have a non-empty value, `@relatedIdentifierType`, and `@relationType` (`[MA]`).
  * Attributes `@relatedMetadataScheme`, `@schemeURI`, and `@schemeType` are permitted **only** when `@relationType` is `HasMetadata` or `IsMetadataFor` (`[MA]`).
* **Funding Reference (`/dc:resource/dc:fundingReferences/dc:fundingReference`):**
  * Must contain a non-empty `dc:funderName` (`[MA/Funding]`).
  * Any `dc:funderIdentifier` must be non-empty and specify `@funderIdentifierType` (`[MA/Funding]`).
  * Must contain a non-empty `dc:awardNumber` (`[MA/Funding]`).
* **Date Format (`[M]`):** Enforces W3CDTF format (`YYYY`, `YYYY-MM`, `YYYY-MM-DD`, optionally with a time component `Thh:mm:ss` and `Z` or `±hh:mm` timezone offset) as well as slash-separated date ranges (e.g., `2025-04-02/2025-04-03` or `2024/2025`) on `dc:dates/dc:date`.
* **License Condition Attributes (`[MA]`):**
  * Validates `oaire:licenseCondition/@uri` as an `http://` or `https://` URL when present
  * Validates `oaire:licenseCondition/@startDate` against `YYYY-MM-DD` when present


### 2. Recommended (R) Warnings & Soft Checks

These rules emit informational `<report>` messages rather than failing validation:

* **Access Rights (`[R/COAR]`):** Recommends specifying **exactly one** `dc:rights` element whose `@rightsURI` matches one of the four COAR Access Right concepts:
  * `http://purl.org/coar/access_right/c_abf2` (*open access*)
  * `http://purl.org/coar/access_right/c_f1cf` (*embargoed access*)
  * `http://purl.org/coar/access_right/c_16ec` (*restricted access*)
  * `http://purl.org/coar/access_right/c_14cb` (*metadata only access*)
* **Title Language (`[R]`):** Recommends adding `@xml:lang` on `dc:title` elements.
* **Creator Identifiers & Affiliation (`[R]`):**  
  * Recommends including a non-empty `dc:nameIdentifier` (e.g., ORCID) for creators when available. 
  * Recommends including a non-empty `dc:affiliation` (optional [O] in the OpenAIRE profile, but reported here as [R]) for creators when available (note that if `@affiliationIdentifier` is present, `@affiliationIdentifierScheme` is hard-enforced under `[MA]` rules).
* **Description Language (`[R]`):** Recommends adding `@xml:lang` on non-empty `dc:description` elements.
* **Abstract Description** (`[MA]` in OpenAIRE, reported as `[R]`): OpenAIRE defines `Abstract` description as mandatory when applicable; this validator emits a soft `[R]` recommendation when no non-empty `dc:description` with `@descriptionType="Abstract"` is present.
* **Subjects & Subject Language (`[R]`):** Recommends including at least one `dc:subject` and adding `@xml:lang` to subject elements.

*  **Resource Language** (`[MA]` in OpenAIRE, reported as `[R]`): OpenAIRE defines `language` as `MA, 0-n` (mandatory when applicable); this validator emits a soft `[R]` recommendation when no non-empty `dc:language` element is present.
* **Language Tags (`[R]`):** Recommends syntactically valid language tags (reported as soft warnings rather than hard failures; full registry validation requires an external IANA/ISO validator):
  * Checks `@xml:lang` on `title`, `description`, and `subject` against a BCP 47-like pattern (`^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$`).
  * Checks `dc:language` against an ISO 639-style language code pattern (`^[A-Za-z]{2,3}([_-][A-Za-z0-9]{2,8})*$`).

* **Alternate Identifier (`[R]`):** Recommends including `dc:alternateIdentifier` (e.g., landing page or secondary ID) when available.

* **Funding Reference** (`[MA]` in OpenAIRE, reported as `[R]`): OpenAIRE defines `fundingReference` as `MA, 0-n` (mandatory when applicable); this validator emits a soft `[R]` warning when no `dc:fundingReference` element is present.

* **License Condition (`[R]`):**
  * Recommends including `oaire:licenseCondition` when available
  * When present, warns if the text value is empty or `@uri` is empty

*Co-authored with Gemini (AI assistant)*
