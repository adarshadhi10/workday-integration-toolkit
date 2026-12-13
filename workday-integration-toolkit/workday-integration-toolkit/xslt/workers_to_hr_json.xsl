<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:wd="urn:com.workday/bsvc">

  <xsl:output method="text" encoding="UTF-8"/>

  <xsl:template match="/">
    <xsl:text>{&#10;  "source": "Workday_Core_HCM",&#10;  "workers": [&#10;</xsl:text>
    <xsl:for-each select="//wd:Worker">
      <xsl:variable name="empId" select="normalize-space(wd:Worker_Reference/wd:ID[@wd:type='Employee_ID'])"/>
      <xsl:variable name="firstName" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Name_Data/wd:Legal_Name_Data/wd:Name_Detail_Data/wd:First_Name)"/>
      <xsl:variable name="lastName" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Name_Data/wd:Legal_Name_Data/wd:Name_Detail_Data/wd:Last_Name)"/>
      <xsl:variable name="email" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Contact_Data/wd:Email_Address_Data/wd:Email_Address)"/>
      <xsl:variable name="active" select="normalize-space(wd:Worker_Data/wd:Employment_Data/wd:Worker_Status_Data/wd:Active)"/>
      <xsl:variable name="costCenter" select="normalize-space(wd:Worker_Data/wd:Organization_Data/wd:Worker_Organization_Data/wd:Organization_Data[wd:Organization_Type_Reference/wd:ID='COST_CENTER']/wd:Organization_Code)"/>

      <xsl:text>    {&#10;</xsl:text>
      <xsl:text>      "employeeId": "</xsl:text><xsl:value-of select="$empId"/><xsl:text>",&#10;</xsl:text>
      <xsl:text>      "fullName": "</xsl:text><xsl:value-of select="concat($firstName, ' ', $lastName)"/><xsl:text>",&#10;</xsl:text>
      <xsl:text>      "email": </xsl:text>
      <xsl:choose>
        <xsl:when test="string-length($email) &gt; 0">
          <xsl:text>"</xsl:text><xsl:value-of select="$email"/><xsl:text>"</xsl:text>
        </xsl:when>
        <xsl:otherwise>null</xsl:otherwise>
      </xsl:choose>
      <xsl:text>,&#10;</xsl:text>
      <xsl:text>      "costCenter": "</xsl:text><xsl:value-of select="$costCenter"/><xsl:text>",&#10;</xsl:text>
      <xsl:text>      "active": </xsl:text>
      <xsl:choose>
        <xsl:when test="$active = '1'">true</xsl:when>
        <xsl:otherwise>false</xsl:otherwise>
      </xsl:choose>
      <xsl:text>&#10;    }</xsl:text>
      <xsl:if test="position() != last()">
        <xsl:text>,</xsl:text>
      </xsl:if>
      <xsl:text>&#10;</xsl:text>
    </xsl:for-each>
    <xsl:text>  ]&#10;}&#10;</xsl:text>
  </xsl:template>
</xsl:stylesheet>
