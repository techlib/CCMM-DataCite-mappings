<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<xsl:stylesheet xmlns:dc="http://datacite.org/schema/kernel-4"
                xmlns:iso="http://purl.oclc.org/dsdl/schematron"
                xmlns:oaire="http://namespace.openaire.eu/schema/oaire/"
                xmlns:saxon="http://saxon.sf.net/"
                xmlns:schold="http://www.ascc.net/xml/schematron"
                xmlns:xhtml="http://www.w3.org/1999/xhtml"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:xsd="http://www.w3.org/2001/XMLSchema"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                version="2.0"><!--Implementers: please note that overriding process-prolog or process-root is 
    the preferred method for meta-stylesheets to use where possible. -->
   <xsl:param name="archiveDirParameter"/>
   <xsl:param name="archiveNameParameter"/>
   <xsl:param name="fileNameParameter"/>
   <xsl:param name="fileDirParameter"/>
   <xsl:variable name="document-uri">
      <xsl:value-of select="document-uri(/)"/>
   </xsl:variable>
   <!--PHASES-->
   <!--PROLOG-->
   <xsl:output xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
               method="xml"
               omit-xml-declaration="no"
               standalone="yes"
               indent="yes"/>
   <!--XSD TYPES FOR XSLT2-->
   <!--KEYS AND FUNCTIONS-->
   <!--DEFAULT RULES-->
   <!--MODE: SCHEMATRON-SELECT-FULL-PATH-->
   <!--This mode can be used to generate an ugly though full XPath for locators-->
   <xsl:template match="*" mode="schematron-select-full-path">
      <xsl:apply-templates select="." mode="schematron-get-full-path"/>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-->
   <!--This mode can be used to generate an ugly though full XPath for locators-->
   <xsl:template match="*" mode="schematron-get-full-path">
      <xsl:apply-templates select="parent::*" mode="schematron-get-full-path"/>
      <xsl:text>/</xsl:text>
      <xsl:choose>
         <xsl:when test="namespace-uri()=''">
            <xsl:value-of select="name()"/>
         </xsl:when>
         <xsl:otherwise>
            <xsl:text>*:</xsl:text>
            <xsl:value-of select="local-name()"/>
            <xsl:text>[namespace-uri()='</xsl:text>
            <xsl:value-of select="namespace-uri()"/>
            <xsl:text>']</xsl:text>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="preceding"
                    select="count(preceding-sibling::*[local-name()=local-name(current())                                   and namespace-uri() = namespace-uri(current())])"/>
      <xsl:text>[</xsl:text>
      <xsl:value-of select="1+ $preceding"/>
      <xsl:text>]</xsl:text>
   </xsl:template>
   <xsl:template match="@*" mode="schematron-get-full-path">
      <xsl:apply-templates select="parent::*" mode="schematron-get-full-path"/>
      <xsl:text>/</xsl:text>
      <xsl:choose>
         <xsl:when test="namespace-uri()=''">@<xsl:value-of select="name()"/>
         </xsl:when>
         <xsl:otherwise>
            <xsl:text>@*[local-name()='</xsl:text>
            <xsl:value-of select="local-name()"/>
            <xsl:text>' and namespace-uri()='</xsl:text>
            <xsl:value-of select="namespace-uri()"/>
            <xsl:text>']</xsl:text>
         </xsl:otherwise>
      </xsl:choose>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-2-->
   <!--This mode can be used to generate prefixed XPath for humans-->
   <xsl:template match="node() | @*" mode="schematron-get-full-path-2">
      <xsl:for-each select="ancestor-or-self::*">
         <xsl:text>/</xsl:text>
         <xsl:value-of select="name(.)"/>
         <xsl:if test="preceding-sibling::*[name(.)=name(current())]">
            <xsl:text>[</xsl:text>
            <xsl:value-of select="count(preceding-sibling::*[name(.)=name(current())])+1"/>
            <xsl:text>]</xsl:text>
         </xsl:if>
      </xsl:for-each>
      <xsl:if test="not(self::*)">
         <xsl:text/>/@<xsl:value-of select="name(.)"/>
      </xsl:if>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-3-->
   <!--This mode can be used to generate prefixed XPath for humans 
	(Top-level element has index)-->
   <xsl:template match="node() | @*" mode="schematron-get-full-path-3">
      <xsl:for-each select="ancestor-or-self::*">
         <xsl:text>/</xsl:text>
         <xsl:value-of select="name(.)"/>
         <xsl:if test="parent::*">
            <xsl:text>[</xsl:text>
            <xsl:value-of select="count(preceding-sibling::*[name(.)=name(current())])+1"/>
            <xsl:text>]</xsl:text>
         </xsl:if>
      </xsl:for-each>
      <xsl:if test="not(self::*)">
         <xsl:text/>/@<xsl:value-of select="name(.)"/>
      </xsl:if>
   </xsl:template>
   <!--MODE: GENERATE-ID-FROM-PATH -->
   <xsl:template match="/" mode="generate-id-from-path"/>
   <xsl:template match="text()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.text-', 1+count(preceding-sibling::text()), '-')"/>
   </xsl:template>
   <xsl:template match="comment()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.comment-', 1+count(preceding-sibling::comment()), '-')"/>
   </xsl:template>
   <xsl:template match="processing-instruction()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.processing-instruction-', 1+count(preceding-sibling::processing-instruction()), '-')"/>
   </xsl:template>
   <xsl:template match="@*" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.@', name())"/>
   </xsl:template>
   <xsl:template match="*" mode="generate-id-from-path" priority="-0.5">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:text>.</xsl:text>
      <xsl:value-of select="concat('.',name(),'-',1+count(preceding-sibling::*[name()=name(current())]),'-')"/>
   </xsl:template>
   <!--MODE: GENERATE-ID-2 -->
   <xsl:template match="/" mode="generate-id-2">U</xsl:template>
   <xsl:template match="*" mode="generate-id-2" priority="2">
      <xsl:text>U</xsl:text>
      <xsl:number level="multiple" count="*"/>
   </xsl:template>
   <xsl:template match="node()" mode="generate-id-2">
      <xsl:text>U.</xsl:text>
      <xsl:number level="multiple" count="*"/>
      <xsl:text>n</xsl:text>
      <xsl:number count="node()"/>
   </xsl:template>
   <xsl:template match="@*" mode="generate-id-2">
      <xsl:text>U.</xsl:text>
      <xsl:number level="multiple" count="*"/>
      <xsl:text>_</xsl:text>
      <xsl:value-of select="string-length(local-name(.))"/>
      <xsl:text>_</xsl:text>
      <xsl:value-of select="translate(name(),':','.')"/>
   </xsl:template>
   <!--Strip characters-->
   <xsl:template match="text()" priority="-1"/>
   <!--SCHEMA SETUP-->
   <xsl:template match="/">
      <svrl:schematron-output xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                              title="OpenAIRE profile rules for DataCite XML (assumes prior DataCite XSD validation; checks OpenAIRE-specific and external vocabularies)"
                              schemaVersion="">
         <xsl:comment>
            <xsl:value-of select="$archiveDirParameter"/>   
		 <xsl:value-of select="$archiveNameParameter"/>  
		 <xsl:value-of select="$fileNameParameter"/>  
		 <xsl:value-of select="$fileDirParameter"/>
         </xsl:comment>
         <svrl:ns-prefix-in-attribute-values uri="http://datacite.org/schema/kernel-4" prefix="dc"/>
         <svrl:ns-prefix-in-attribute-values uri="http://namespace.openaire.eu/schema/oaire/" prefix="oaire"/>
         <svrl:ns-prefix-in-attribute-values uri="http://www.w3.org/XML/1998/namespace" prefix="xml"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">openaire-mandatory-m-ma</xsl:attribute>
            <xsl:attribute name="name">openaire-mandatory-m-ma</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M4"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">openaire-recommended-r</xsl:attribute>
            <xsl:attribute name="name">openaire-recommended-r</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M5"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">openaire-controlled-vocabularies-and-cross-field</xsl:attribute>
            <xsl:attribute name="name">openaire-controlled-vocabularies-and-cross-field</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M6"/>
      </svrl:schematron-output>
   </xsl:template>
   <!--SCHEMATRON PATTERNS-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">OpenAIRE profile rules for DataCite XML (assumes prior DataCite XSD validation; checks OpenAIRE-specific and external vocabularies)</svrl:text>
   <!--PATTERN openaire-mandatory-m-ma-->
   <!--RULE -->
   <xsl:template match="/dc:resource" priority="1010" mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="/dc:resource"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:identifier[normalize-space() != '' and normalize-space(@identifierType) != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:identifier[normalize-space() != '' and normalize-space(@identifierType) != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] Missing or empty identifier or identifierType attribute.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:creators/dc:creator/dc:creatorName[normalize-space() != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:creators/dc:creator/dc:creatorName[normalize-space() != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] At least one non-empty creatorName is required.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:titles/dc:title[normalize-space() != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:titles/dc:title[normalize-space() != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] At least one non-empty title is required.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count(dc:resourceType) = 1 and dc:resourceType[           lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')         ]"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count(dc:resourceType) = 1 and dc:resourceType[ lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other') ]">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] Exactly one resourceType is required with a valid resourceTypeGeneral value.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:publicationYear[matches(normalize-space(), '^[0-9]{4}$')]"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:publicationYear[matches(normalize-space(), '^[0-9]{4}$')]">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] Missing or invalid publicationYear; expected 4-digit year (YYYY).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:dates/dc:date[           normalize-space() != '' and normalize-space(@dateType) != ''         ]"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:dates/dc:date[ normalize-space() != '' and normalize-space(@dateType) != '' ]">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] At least one non-empty date with a non-empty @dateType attribute is required.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:creators/dc:creator/dc:affiliation"
                 priority="1009"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:creators/dc:creator/dc:affiliation"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@affiliationIdentifier) or normalize-space(@affiliationIdentifierScheme) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@affiliationIdentifier) or normalize-space(@affiliationIdentifierScheme) != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] creator/affiliation with @affiliationIdentifier must specify @affiliationIdentifierScheme.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights"
                 priority="1008"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(empty(.)) and (normalize-space() != '' or normalize-space(@rightsURI) != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(empty(.)) and (normalize-space() != '' or normalize-space(@rightsURI) != '')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] rights element must have a non-empty value or @rightsURI.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:publisher" priority="1007" mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:publisher"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space() != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] publisher element must not be empty when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:subjects/dc:subject"
                 priority="1006"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:subjects/dc:subject"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space() != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] subject element must not be empty when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:descriptions/dc:description"
                 priority="1005"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:descriptions/dc:description"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != '' and normalize-space(@descriptionType) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space() != '' and normalize-space(@descriptionType) != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] description must be non-empty and include @descriptionType.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:language" priority="1004" mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:language"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space() != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] language element must not be empty when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:contributors/dc:contributor"
                 priority="1003"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:contributors/dc:contributor"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(@contributorType) != '' and dc:contributorName[normalize-space() != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(@contributorType) != '' and dc:contributorName[normalize-space() != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] contributor must specify @contributorType and a non-empty contributorName.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(dc:nameIdentifier) or dc:nameIdentifier[normalize-space() != '' and normalize-space(@nameIdentifierScheme) != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(dc:nameIdentifier) or dc:nameIdentifier[normalize-space() != '' and normalize-space(@nameIdentifierScheme) != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] contributor/nameIdentifier must be non-empty and specify @nameIdentifierScheme.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(dc:affiliation/@affiliationIdentifier) or dc:affiliation[normalize-space(@affiliationIdentifierScheme) != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(dc:affiliation/@affiliationIdentifier) or dc:affiliation[normalize-space(@affiliationIdentifierScheme) != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] contributor/affiliation with @affiliationIdentifier must specify @affiliationIdentifierScheme.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:alternateIdentifiers/dc:alternateIdentifier"
                 priority="1002"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:alternateIdentifiers/dc:alternateIdentifier"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != '' and normalize-space(@alternateIdentifierType) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space() != '' and normalize-space(@alternateIdentifierType) != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] alternateIdentifier must be non-empty and specify @alternateIdentifierType.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:relatedIdentifiers/dc:relatedIdentifier"
                 priority="1001"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:relatedIdentifiers/dc:relatedIdentifier"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space() != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space() != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] relatedIdentifier value must not be empty.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(@relatedIdentifierType) != '' and normalize-space(@relationType) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(@relatedIdentifierType) != '' and normalize-space(@relationType) != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] relatedIdentifier must specify both relatedIdentifierType and relationType.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="           not(@relatedMetadataScheme or @schemeURI or @schemeType)           or (@relationType = ('HasMetadata', 'IsMetadataFor'))         "/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@relatedMetadataScheme or @schemeURI or @schemeType) or (@relationType = ('HasMetadata', 'IsMetadataFor'))">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] @relatedMetadataScheme, @schemeURI, and @schemeType may only be used when @relationType is 'HasMetadata' or 'IsMetadataFor'.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:fundingReferences/dc:fundingReference"
                 priority="1000"
                 mode="M4">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:fundingReferences/dc:fundingReference"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:funderName[normalize-space() != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:funderName[normalize-space() != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA/Funding] fundingReference must contain a non-empty funderName.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(dc:funderIdentifier) or dc:funderIdentifier[normalize-space() != '' and normalize-space(@funderIdentifierType) != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(dc:funderIdentifier) or dc:funderIdentifier[normalize-space() != '' and normalize-space(@funderIdentifierType) != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA/Funding] funderIdentifier must be non-empty and specify funderIdentifierType.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="dc:awardNumber[normalize-space() != '']"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="dc:awardNumber[normalize-space() != '']">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA/Funding] fundingReference must contain a non-empty awardNumber (M, 0-1 in the OpenAIRE profile).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M4"/>
   <xsl:template match="@*|node()" priority="-2" mode="M4">
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M4"/>
   </xsl:template>
   <!--PATTERN openaire-recommended-r-->
   <!--RULE -->
   <xsl:template match="/dc:resource" priority="1001" mode="M5">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="/dc:resource"/>
      <!--REPORT -->
      <xsl:if test="dc:titles/dc:title[not(@xml:lang) or normalize-space(@xml:lang) = '']">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="dc:titles/dc:title[not(@xml:lang) or normalize-space(@xml:lang) = '']">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include xml:lang attribute on title elements.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:creators/dc:creator/dc:nameIdentifier[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:creators/dc:creator/dc:nameIdentifier[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include creator nameIdentifier (e.g., ORCID) when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:creators/dc:creator/dc:affiliation[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:creators/dc:creator/dc:affiliation[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include creator affiliation when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="dc:descriptions/dc:description[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="dc:descriptions/dc:description[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include xml:lang attribute on description elements.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:subjects/dc:subject[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:subjects/dc:subject[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include at least one subject when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="dc:subjects/dc:subject[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="dc:subjects/dc:subject[normalize-space() != '' and (not(@xml:lang) or normalize-space(@xml:lang) = '')]">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include xml:lang attribute on subject elements.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:language[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:language[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include language.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:alternateIdentifiers/dc:alternateIdentifier[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:alternateIdentifiers/dc:alternateIdentifier[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include alternateIdentifier when available (e.g. landing page or secondary ID).
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(//oaire:licenseCondition[normalize-space() != ''])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(//oaire:licenseCondition[normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include oaire:licenseCondition when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:fundingReferences/dc:fundingReference)">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:fundingReferences/dc:fundingReference)">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R] Recommended: include fundingReference information when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="not(dc:descriptions/dc:description[           normalize-space(@descriptionType) = 'Abstract' and normalize-space() != ''         ])">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="not(dc:descriptions/dc:description[ normalize-space(@descriptionType) = 'Abstract' and normalize-space() != '' ])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [MA] Recommended/Applicable: include a non-empty description with descriptionType='Abstract' when available.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="         (dc:rightsList/dc:rights | dc:rights)[normalize-space(@rightsURI) = 'http://purl.org/coar/access_right/c_f1cf']         and empty(dc:dates/dc:date[@dateType = 'Available'][normalize-space() != ''])       ">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="(dc:rightsList/dc:rights | dc:rights)[normalize-space(@rightsURI) = 'http://purl.org/coar/access_right/c_f1cf'] and empty(dc:dates/dc:date[@dateType = 'Available'][normalize-space() != ''])">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
      [R/Embargo] Record indicates embargoed access, consider including a non-empty date with dateType='Available'.
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="count((dc:rightsList/dc:rights | dc:rights)[           normalize-space(@rightsURI) = (             'http://purl.org/coar/access_right/c_abf2',             'http://purl.org/coar/access_right/c_f1cf',             'http://purl.org/coar/access_right/c_16ec',             'http://purl.org/coar/access_right/c_14cb'           )         ]) != 1">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="count((dc:rightsList/dc:rights | dc:rights)[ normalize-space(@rightsURI) = ( 'http://purl.org/coar/access_right/c_abf2', 'http://purl.org/coar/access_right/c_f1cf', 'http://purl.org/coar/access_right/c_16ec', 'http://purl.org/coar/access_right/c_14cb' ) ]) != 1">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
        [R/COAR] Consider specifying exactly one OpenAIRE Access Rights element using @rightsURI from the four COAR Access Right concepts (c_abf2, c_f1cf, c_16ec, c_14cb).
      </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M5"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="//oaire:licenseCondition" priority="1000" mode="M5">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="//oaire:licenseCondition"/>
      <!--REPORT -->
      <xsl:if test="normalize-space() = ''">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space() = ''">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
          [R] oaire:licenseCondition value is empty.
        </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="@uri and normalize-space(@uri) = ''">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="@uri and normalize-space(@uri) = ''">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
          [R] oaire:licenseCondition/@uri is empty when present.
        </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <!--REPORT -->
      <xsl:if test="@startDate and not(matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'))">
         <svrl:successful-report xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                 test="@startDate and not(matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'))">
            <xsl:attribute name="location">
               <xsl:apply-templates select="." mode="schematron-select-full-path"/>
            </xsl:attribute>
            <svrl:text>
          [R] oaire:licenseCondition/@startDate should follow YYYY-MM-DD format when present.
        </svrl:text>
         </svrl:successful-report>
      </xsl:if>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M5"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M5"/>
   <xsl:template match="@*|node()" priority="-2" mode="M5">
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M5"/>
   </xsl:template>
   <!--PATTERN openaire-controlled-vocabularies-and-cross-field-->
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:resourceType" priority="1004" mode="M6">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:resourceType"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@resourceTypeGeneral) or lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@resourceTypeGeneral) or lower-case(normalize-space(@resourceTypeGeneral)) = ('literature', 'dataset', 'software', 'other')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [OpenAIRE] resourceTypeGeneral must be literature, dataset, software, or other when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights"
                 priority="1003"
                 mode="M6">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:rightsList/dc:rights | /dc:resource/dc:rights"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@rightsIdentifierScheme) or @rightsIdentifierScheme = ('SPDX', 'COAR')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@rightsIdentifierScheme) or @rightsIdentifierScheme = ('SPDX', 'COAR')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [OpenAIRE] rights/@rightsIdentifierScheme must be SPDX or COAR when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@schemeURI) or normalize-space(@schemeURI) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@schemeURI) or normalize-space(@schemeURI) != ''">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [R] rights/@schemeURI must not be empty when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:language | /dc:resource/dc:titles/dc:title[@xml:lang] | /dc:resource/dc:descriptions/dc:description[@xml:lang] | /dc:resource/dc:subjects/dc:subject[@xml:lang]"
                 priority="1002"
                 mode="M6">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:language | /dc:resource/dc:titles/dc:title[@xml:lang] | /dc:resource/dc:descriptions/dc:description[@xml:lang] | /dc:resource/dc:subjects/dc:subject[@xml:lang]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="self::dc:language or matches(normalize-space(@xml:lang), '^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="self::dc:language or matches(normalize-space(@xml:lang), '^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [R] xml:lang must have a syntactically plausible BCP 47 language tag.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(self::dc:language) or matches(normalize-space(), '^[A-Za-z]{2,3}([_-][A-Za-z0-9]{2,8})*$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(self::dc:language) or matches(normalize-space(), '^[A-Za-z]{2,3}([_-][A-Za-z0-9]{2,8})*$')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [R] language should use an ISO 639 language code, optionally with a subtag.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/dc:resource/dc:dates/dc:date" priority="1001" mode="M6">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/dc:resource/dc:dates/dc:date"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(normalize-space(), '^[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?(/[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?)?$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="matches(normalize-space(), '^[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?(/[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?)?$')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [M] date must use YYYY, YYYY-MM, or YYYY-MM-DD format (or a range separated by '/').
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="//oaire:licenseCondition" priority="1000" mode="M6">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="//oaire:licenseCondition"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@uri) or matches(normalize-space(@uri), '^https?://\S+$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@uri) or matches(normalize-space(@uri), '^https?://\S+$')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] licenseCondition/@uri must be a URL when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(@startDate) or matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(@startDate) or matches(normalize-space(@startDate), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')">
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [MA] licenseCondition/@startDate must use YYYY-MM-DD when present.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M6"/>
   <xsl:template match="@*|node()" priority="-2" mode="M6">
      <xsl:apply-templates select="*|comment()|processing-instruction()" mode="M6"/>
   </xsl:template>
</xsl:stylesheet>
