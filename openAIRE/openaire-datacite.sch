<?xml version='1.0' encoding='UTF-8'?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" queryBinding="xslt2">

  <title>OpenAIRE profile rules for DataCite XML (assumes prior DataCite XSD validation; checks OpenAIRE-specific and external vocabularies)</title>

  <!-- Validation contract:
       1) Validate the XML against the selected DataCite kernel XSD first.
       2) Run this Schematron for OpenAIRE profile requirements.
       3) COAR URI syntax and the profile's enumerated Access Rights are checked locally;
          live membership in external vocabularies is not dynamically queried. -->

  <ns prefix="dc" uri="http://datacite.org/schema/kernel-4"/>
  <ns prefix="oaire" uri="http://namespace.openaire.eu/schema/oaire/"/>
  <ns prefix="xml" uri="http://www.w3.org/XML/1998/namespace"/>

  <!-- 1. MANDATORY (M) AND MANDATORY IF APPLICABLE (MA) RULES -->
  <pattern id="openaire-mandatory-m-ma">
    <rule context="/dc:resource">

      <!-- [M] Identifier and identifierType -->
      <assert test="dc:identifier[normalize-space() != '' and normalize-space(@identifierType) != '']">
        [M] Missing or empty identifier or identifierType attribute.
      </assert>

      <!-- [M] At least one non-empty creatorName -->
      <assert test="dc:creators/dc:creator/dc:creatorName[normalize-space() != '']">
        [M] At least one non-empty creatorName is required.
      </assert>

      <!-- [M] At least one non-empty title -->
      <assert test="dc:titles/dc:title[normalize-space() != '']">
        [M] At least one non-empty title is required.
      </assert>

      <!-- [M] OpenAIRE resource type: single resourceType with valid resourceTypeGeneral (text value optional). -->
      <assert test="count(dc:resourceType) = 1 and dc:resourceType[
          lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')
        ]">
        [M] Exactly one resourceType is required with a valid resourceTypeGeneral value.
      </assert>

      <!-- [M] PublicationYear in YYYY format (if using dc:publicationYear element) -->
      <assert test="dc:publicationYear[matches(normalize-space(), '^[0-9]{4}$')]">
        [M] Missing or invalid publicationYear; expected 4-digit year (YYYY).
      </assert>

      <!-- [M] At least one non-empty date with dateType present; DataCite XSD checks the controlled value. -->
      <assert test="dc:dates/dc:date[           normalize-space() != '' and normalize-space(@dateType) != ''         ]">
        [M] At least one non-empty date with a non-empty @dateType attribute is required.
      </assert>

    </rule>

<!--    [MA] Date content check; DataCite XSD checks @dateType's controlled value.
    <rule context="/dc:resource/dc:dates/dc:date">
      <assert test="normalize-space() != ''">
        [MA] date element must not be empty.
      </assert>
    </rule>-->

    <rule context="/dc:resource/dc:creators/dc:creator/dc:affiliation">
      <assert test="not(@affiliationIdentifier) or normalize-space(@affiliationIdentifierScheme) != ''">
        [MA] creator/affiliation with @affiliationIdentifier must specify @affiliationIdentifierScheme.
      </assert>
    </rule>

    <!-- [MA] Rights elements; OpenAIRE-specific @rightsURI and rightsIdentifierScheme checks are handled separately. -->
    <rule context="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights">
      <assert test="not(empty(.)) and (normalize-space() != '' or normalize-space(@rightsURI) != '')">
        [MA] rights element must have a non-empty value or @rightsURI.
      </assert>
    </rule>

    <!-- [MA] Publisher (0-n): if present, must not be empty -->
    <rule context="/dc:resource/dc:publisher">
      <assert test="normalize-space() != ''">
        [MA] publisher element must not be empty when present.
      </assert>
    </rule>

    <!-- [MA] Subject (0-n): if present, must not be empty -->
    <rule context="/dc:resource/dc:subjects/dc:subject">
      <assert test="normalize-space() != ''">
        [MA] subject element must not be empty when present.
      </assert>
    </rule>

    <!-- [MA] Description (0-n): when present, @descriptionType is mandatory -->
    <rule context="/dc:resource/dc:descriptions/dc:description">
      <assert test="normalize-space() != '' and normalize-space(@descriptionType) != ''">
        [MA] description must be non-empty and include @descriptionType.
      </assert>
    </rule>

    <!-- [MA] Language (0-n): when present, must not be empty -->
    <rule context="/dc:resource/dc:language">
      <assert test="normalize-space() != ''">
        [MA] language element must not be empty when present.
      </assert>
    </rule>

    <!-- [MA] Contributor (0-n): when present, @contributorType and contributorName are mandatory; XSD checks contributorType's controlled value. -->
    <rule context="/dc:resource/dc:contributors/dc:contributor">
      <assert test="normalize-space(@contributorType) != '' and dc:contributorName[normalize-space() != '']">
        [MA] contributor must specify @contributorType and a non-empty contributorName.
      </assert>
      <assert test="not(dc:nameIdentifier) or dc:nameIdentifier[normalize-space() != '' and normalize-space(@nameIdentifierScheme) != '']">
        [MA] contributor/nameIdentifier must be non-empty and specify @nameIdentifierScheme.
      </assert>
      <assert test="not(dc:affiliation/@affiliationIdentifier) or dc:affiliation[normalize-space(@affiliationIdentifierScheme) != '']">
        [MA] contributor/affiliation with @affiliationIdentifier must specify @affiliationIdentifierScheme.
      </assert>
    </rule>

    <!-- [MA] AlternateIdentifier: when present, value and @alternateIdentifierType are required -->
    <rule context="/dc:resource/dc:alternateIdentifiers/dc:alternateIdentifier">
      <assert test="normalize-space() != '' and normalize-space(@alternateIdentifierType) != ''">
        [MA] alternateIdentifier must be non-empty and specify @alternateIdentifierType.
      </assert>
    </rule>

    <!-- [MA] RelatedIdentifier: when present, value, relatedIdentifierType, and relationType are required;
         relatedMetadataScheme, schemeURI, and schemeType may only be used with HasMetadata / IsMetadataFor -->
    <rule context="/dc:resource/dc:relatedIdentifiers/dc:relatedIdentifier">
      <assert test="normalize-space() != ''">
        [MA] relatedIdentifier value must not be empty.
      </assert>
      <assert test="normalize-space(@relatedIdentifierType) != '' and normalize-space(@relationType) != ''">
        [MA] relatedIdentifier must specify both relatedIdentifierType and relationType.
      </assert>
      <assert test="           not(@relatedMetadataScheme or @schemeURI or @schemeType)           or (@relationType = ('HasMetadata', 'IsMetadataFor'))         ">
        [MA] @relatedMetadataScheme, @schemeURI, and @schemeType may only be used when @relationType is 'HasMetadata' or 'IsMetadataFor'.
      </assert>
    </rule>

    <!-- [MA] FundingReference: funderName is required; funderIdentifier requires funderIdentifierType -->
    <rule context="/dc:resource/dc:fundingReferences/dc:fundingReference">
      <assert test="dc:funderName[normalize-space() != '']">
        [MA/Funding] fundingReference must contain a non-empty funderName.
      </assert>
      <assert test="not(dc:funderIdentifier) or dc:funderIdentifier[normalize-space() != '' and normalize-space(@funderIdentifierType) != '']">
        [MA/Funding] funderIdentifier must be non-empty and specify funderIdentifierType.
      </assert>
      <assert test="dc:awardNumber[normalize-space() != '']">
        [MA/Funding] fundingReference must contain a non-empty awardNumber (M, 0-1 in the OpenAIRE profile).
      </assert>
    </rule>
  </pattern>

  <!-- 2. RECOMMENDED (R) RULES -->
  <pattern id="openaire-recommended-r">
    <rule context="/dc:resource">

      <!-- [R] Title language (xml:lang) -->
      <report test="dc:titles/dc:title[not(@xml:lang) or normalize-space(@xml:lang) = '']">
        [R] Recommended: include xml:lang attribute on title elements.
      </report>

      <!-- [R] Creator nameIdentifier and affiliation -->
      <report test="not(dc:creators/dc:creator/dc:nameIdentifier[normalize-space() != ''])">
        [R] Recommended: include creator nameIdentifier (e.g., ORCID) when available.
      </report>
      <report test="not(dc:creators/dc:creator/dc:affiliation[normalize-space() != ''])">
        [R] Recommended: include creator affiliation when available.
      </report>

      <!-- [R] Description xml:lang when present -->
      <report test="dc:descriptions/dc:description[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
        [R] Recommended: include xml:lang attribute on description elements.
      </report>

      <!-- [R] Subject presence and xml:lang -->
      <report test="not(dc:subjects/dc:subject[normalize-space() != ''])">
        [R] Recommended: include at least one subject when available.
      </report>
      <report test="dc:subjects/dc:subject[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
        [R] Recommended: include xml:lang attribute on subject elements.
      </report>

      <!-- [R] Language -->
      <report test="not(dc:language[normalize-space() != ''])">
        [R] Recommended: include language.
      </report>

      <!-- [R] AlternateIdentifier -->
      <report test="not(dc:alternateIdentifiers/dc:alternateIdentifier[normalize-space() != ''])">
        [R] Recommended: include alternateIdentifier when available (e.g. landing page or secondary ID).
      </report>

      <!-- [R] LicenseCondition (occurrence 1 recommended) -->
      <report test="not(//oaire:licenseCondition[normalize-space() != ''])">
        [R] Recommended: include oaire:licenseCondition when available.
      </report>

      <!-- [R] FundingReference when available -->
      <report test="not(dc:fundingReferences/dc:fundingReference)">
        [R] Recommended: include fundingReference information when available.
      </report>

      <!-- [MA/R] Abstract description (Mandatory when applicable) -->
      <report test="not(dc:descriptions/dc:description[
          normalize-space(@descriptionType) = 'Abstract' and normalize-space() != ''
        ])">
        [MA] Recommended/Applicable: include a non-empty description with descriptionType='Abstract' when available.
      </report>

      <!-- [R/Embargo] If the COAR access-right URI denotes embargoed access, recommend an Available date. -->
      <report test="
        (dc:rightsList/dc:rights | dc:rights)[normalize-space(@rightsURI) = 'http://purl.org/coar/access_right/c_f1cf']
        and empty(dc:dates/dc:date[@dateType = 'Available'][normalize-space() != ''])
      ">
      [R/Embargo] Record indicates embargoed access, consider including a non-empty date with dateType='Available'.
      </report>

      <!-- [R/COAR] Recommend using exactly one OpenAIRE Access Rights value with @rightsURI from the four COAR concepts. -->
      <report test="count((dc:rightsList/dc:rights | dc:rights)[
          normalize-space(@rightsURI) = (
            'http://purl.org/coar/access_right/c_abf2',
            'http://purl.org/coar/access_right/c_f1cf',
            'http://purl.org/coar/access_right/c_16ec',
            'http://purl.org/coar/access_right/c_14cb'
          )
        ]) != 1">
        [R/COAR] Consider specifying exactly one OpenAIRE Access Rights element using @rightsURI from the four COAR Access Right concepts (c_abf2, c_f1cf, c_16ec, c_14cb).
      </report>

  </rule>

      <!-- [R] LicenseCondition checks when present (reported as recommendation, not a hard failure). -->
      <rule context="//oaire:licenseCondition">
        <report test="normalize-space() = ''">
          [R] oaire:licenseCondition value is empty.
        </report>
        <report test="@uri and normalize-space(@uri) = ''">
          [R] oaire:licenseCondition/@uri is empty when present.
        </report>
        <report test="@startDate and not(matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'))">
          [R] oaire:licenseCondition/@startDate should follow YYYY-MM-DD format when present.
        </report>
      </rule>

  </pattern>


  <!-- 3. OPENAIRE-SPECIFIC AND EXTERNAL VOCABULARIES.
       DataCite controlled values are expected to have been validated by DataCite XSD.
       This layer checks profile-specific constraints and the external COAR vocabulary
       values/URI patterns that can be checked locally without dereferencing remote terms. -->
  <pattern id="openaire-controlled-vocabularies-and-cross-field">
    <!-- OpenAIRE-specific controlled values and external vocabularies.
         DataCite enumerations are intentionally not repeated here: the input is assumed
         to have passed validation against the applicable DataCite XSD version. -->

    <!-- OpenAIRE resourceTypeGeneral is a profile-specific list. -->
    <rule context="/dc:resource/dc:resourceType">
      <assert test="not(@resourceTypeGeneral) or lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')">
        [OpenAIRE] resourceTypeGeneral must be literature, dataset, software, or other when present.
      </assert>
    </rule>

    <!--it is not clear that @resourceTypeGeneral should be really checked in the case of relatedIdentifier
    <rule context="/dc:resource/dc:relatedIdentifiers/dc:relatedIdentifier">
      <assert test="not(@resourceTypeGeneral) or lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')">
        [OpenAIRE] relatedIdentifier/@resourceTypeGeneral must be literature, dataset, software, or other when present.
      </assert>
    </rule>-->

    <!-- OpenAIRE explicitly restricts rightsIdentifierScheme to these two values. -->
    <rule context="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights">
      <assert test="not(@rightsIdentifierScheme) or @rightsIdentifierScheme = ('SPDX', 'COAR')">
        [OpenAIRE] rights/@rightsIdentifierScheme must be SPDX or COAR when present.
      </assert>
      <assert test="not(@schemeURI) or normalize-space(@schemeURI) != ''">
        [R] rights/@schemeURI must not be empty when present.
      </assert>
    </rule>

    <!-- OpenAIRE Access Rights: COAR concept membership is checked against the profile's four required URIs above. -->

    <!-- Language tags: syntactic BCP 47-like check. Full registry validation
         requires an external IANA registry-aware validator. -->
    <rule context="/dc:resource/dc:language | /dc:resource/dc:titles/dc:title[@xml:lang] | /dc:resource/dc:descriptions/dc:description[@xml:lang] | /dc:resource/dc:subjects/dc:subject[@xml:lang]">
      <assert test="self::dc:language or matches(normalize-space(@xml:lang), '^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$')">
        [R] xml:lang must have a syntactically plausible BCP 47 language tag.
      </assert>
      <assert test="not(self::dc:language) or matches(normalize-space(), '^[A-Za-z]{2,3}([_-][A-Za-z0-9]{2,8})*$')">
        [R] language should use an ISO 639 language code, optionally with a subtag.
      </assert>
    </rule>

    <!-- Publication date format: W3CDTF single date or range (YYYY[-MM[-DD]][/YYYY[-MM[-DD]]]);
     timezone/Zulu additions remain excluded. -->
    <rule context="/dc:resource/dc:dates/dc:date">
      <assert test="matches(normalize-space(), '^[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?(/[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?)?$')">
        [M] date must use YYYY, YYYY-MM, or YYYY-MM-DD format (or a range separated by '/').
      </assert>
    </rule>

    <!-- License condition: URI and startDate are MA attributes; validate their
         syntax when present without making them unconditional requirements. -->
    <rule context="//oaire:licenseCondition">
      <assert test="not(@uri) or matches(normalize-space(@uri), '^https?://\S+$')">
        [MA] licenseCondition/@uri must be a URL when present.
      </assert>
      <assert test="not(@startDate) or matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')">
        [MA] licenseCondition/@startDate must use YYYY-MM-DD when present.
      </assert>
    </rule>

    <!-- V pattern id="openaire-recommended-r", uvnitř <rule context="/dc:resource"> -->

  </pattern>



</schema>
