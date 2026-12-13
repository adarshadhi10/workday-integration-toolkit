<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:wd="urn:com.workday/bsvc">

  <xsl:output method="text" encoding="UTF-8"/>
  <xsl:variable name="nl" select="'&#10;'"/>

  <xsl:template match="/">
    <xsl:text>Employee_ID,Full_Name,Work_Email,Job_Profile,Location,Cost_Center_Code,Supervisory_Org,Hire_Date,Status</xsl:text>
    <xsl:value-of select="$nl"/>

    <!-- Filter active workers only (Document Transformation / Core Connector pattern) -->
    <xsl:for-each select="//wd:Worker[wd:Worker_Data/wd:Employment_Data/wd:Worker_Status_Data/wd:Active = '1']">
      <xsl:variable name="empId" select="normalize-space(wd:Worker_Reference/wd:ID[@wd:type='Employee_ID'])"/>
      <xsl:variable name="firstName" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Name_Data/wd:Legal_Name_Data/wd:Name_Detail_Data/wd:First_Name)"/>
      <xsl:variable name="lastName" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Name_Data/wd:Legal_Name_Data/wd:Name_Detail_Data/wd:Last_Name)"/>
      <xsl:variable name="email" select="normalize-space(wd:Worker_Data/wd:Personal_Data/wd:Contact_Data/wd:Email_Address_Data/wd:Email_Address)"/>
      <xsl:variable name="jobProfile" select="normalize-space(wd:Worker_Data/wd:Employment_Data/wd:Worker_Job_Data/wd:Position_Data/wd:Job_Profile_Summary_Data/wd:Job_Profile_Name)"/>
      <xsl:variable name="location" select="normalize-space(wd:Worker_Data/wd:Employment_Data/wd:Worker_Job_Data/wd:Position_Data/wd:Business_Site_Summary_Data/wd:Name)"/>
      <xsl:variable name="costCenter" select="normalize-space(wd:Worker_Data/wd:Organization_Data/wd:Worker_Organization_Data/wd:Organization_Data[wd:Organization_Type_Reference/wd:ID='COST_CENTER']/wd:Organization_Code)"/>
      <xsl:variable name="supOrg" select="normalize-space(wd:Worker_Data/wd:Organization_Data/wd:Worker_Organization_Data/wd:Organization_Data[wd:Organization_Type_Reference/wd:ID='SUPERVISORY']/wd:Organization_Name)"/>
      <xsl:variable name="hireDate" select="normalize-space(wd:Worker_Data/wd:Employment_Data/wd:Worker_Status_Data/wd:Hire_Date)"/>

      <xsl:value-of select="$empId"/><xsl:text>,</xsl:text>
      <xsl:text>"</xsl:text><xsl:value-of select="concat($firstName, ' ', $lastName)"/><xsl:text>",</xsl:text>
      <xsl:choose>
        <xsl:when test="string-length($email) &gt; 0">
          <xsl:value-of select="$email"/>
        </xsl:when>
        <xsl:otherwise>NOT_PROVISIONED</xsl:otherwise>
      </xsl:choose>
      <xsl:text>,"</xsl:text><xsl:value-of select="$jobProfile"/><xsl:text>",</xsl:text>
      <xsl:text>"</xsl:text><xsl:value-of select="$location"/><xsl:text>",</xsl:text>
      <xsl:value-of select="$costCenter"/><xsl:text>,</xsl:text>
      <xsl:text>"</xsl:text><xsl:value-of select="$supOrg"/><xsl:text>",</xsl:text>
      <xsl:value-of select="$hireDate"/><xsl:text>,ACTIVE</xsl:text>
      <xsl:value-of select="$nl"/>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>
