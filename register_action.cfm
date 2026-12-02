
<cfparam  name="FORM.name" default="">
<cfparam  name="FORM.email" default="">
<cfparam  name="FORM.password" default="">
<cfparam  name="FORM.confirmpassword" default="">
<cfparam  name="FORM.dob" default="">
<cfparam  name="FORM.aboutme" default="">
<cfparam  name="FORM.profession" default="">
<cfparam  name="FORM.hobby" default="">
<cfparam  name="FORM.IC" default="">
<cfparam  name="FORM.age" default="">
<cfparam  name="FORM.gender" default="">
<cfparam  name="FORM.contactpreference" default="0">
<cfparam  name="FORM.expectedSal" default="0">
<cfparam  name="FORM.expYears" default="0">

<!---  avoid users from accessing the url directly without submitting form --->
<cfif CGI.REQUEST_METHOD eq "GET" || structIsEmpty(FORM)>
  <cflocation  url="register.cfm" addtoken="false">
</cfif>

<!--- server-side validation --->
<cfif NOT structKeyExists(FORM, "name") OR NOT len(trim(FORM.name))
   OR NOT structKeyExists(FORM, "email") OR NOT len(trim(FORM.email))
   OR NOT structKeyExists(FORM, "password") OR NOT len(trim(FORM.password))
   OR NOT structKeyExists(FORM, "confirmpassword") OR NOT len(trim(FORM.confirmpassword))
   OR NOT structKeyExists(FORM, "ic") OR NOT len(trim(FORM.ic))
   OR NOT structKeyExists(FORM, "dob") OR NOT len(trim(FORM.dob))
   OR NOT structKeyExists(FORM, "gender") OR NOT len(trim(FORM.gender))>

    <cfset SESSION.errorMsg="All field must be filled">
    <cflocation  url="register.cfm" addtoken="false">

</cfif>


<cfif queryResult.recordCount gt 0>
  <cfset SESSION.errorMsg = "Email is already registered">
  <cflocation  url="register.cfm" addtoken="false">
</cfif>

<!--- CHECKING DATE IS VALID --->
<cfif NOT isDate(FORM.dob)>
  <cfset SESSION.errorMsg = "Date of birth is invalid.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- CHECKING PROFESSION IS VALID --->
<cfif NOT isNumeric(FORM.profession) OR val(FORM.profession) LTE 0>
  <cfset SESSION.errorMsg = "Please select a valid profession.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- CHECKING IF PASSWORD MATCHES --->
<cfif compare(FORM.password, FORM.confirmpassword) NEQ 0>
  <cfset SESSION.errorMsg = "Passwords do not match.">
   <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- HASHING PASSWORD --->
<cfset hashedPassword = lCase(hash(trim(FORM.password), "SHA-256"))>

<!--- Contact MASKING BIT OR --->
<cfset contactMask = 0>

<cfloop list="#FORM.contactpreference#" index="bitVal">
  <cfif isNumeric(bitVal)>
    <cfset contactMask = bitOr(contactMask, val(bitVal))>
  </cfif>
</cfloop>

<!--- INSERT INTO DATABASE using STORED PROCEDURE--->
<cfset newUserID = 0>
<cfset spResult = 0>

<cfstoredproc procedure="dbo.sspUSRDataInsert" datasource="#this.datasource#">

  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_name"          value="#trim(FORM.name)#">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_email"         value="#trim(FORM.email)#">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_passwdhash"    value="#hashedPassword#">
  <cfprocparam cfsqltype="CF_SQL_TIMESTAMP" type="in" dbvarname="@adt_dob"          value="#FORM.dob#">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_aboutme"       value="#trim(FORM.aboutme)#">
  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in" dbvarname="@ai_profid"        value="#val(FORM.profession)#">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_ic"            value="#trim(FORM.IC)#">
  <cfprocparam cfsqltype="CF_SQL_SMALLINT"  type="in" dbvarname="@asi_age"          value="#val(FORM.age)#">
  <cfprocparam cfsqltype="CF_SQL_CHAR"      type="in" dbvarname="@aa_gender"        value="#trim(FORM.gender)#">
  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in" dbvarname="@ab_contactmask"   value="#contactMask#">
  <cfprocparam cfsqltype="CF_SQL_MONEY"     type="in" dbvarname="@amn_expectedsal"  value="#val(FORM.expectedSal)#">
  <cfprocparam cfsqltype="CF_SQL_NUMERIC"   type="in" dbvarname="@an_expyears"      value="#val(FORM.expYears)#" scale="1">

  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_new_userid"   variable="newUserID">
  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_result"       variable="spResult">
</cfstoredproc>

<!--- HANDLE ERRORR : -1 (DUPLICATED EMAIL) --->
<cfif spResult="-1">
  <cfset SESSION.errorMsg = "This email is already registered.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- Handle unexpected failure --->
<cfif spResult NEQ 1 OR newUserID LTE 0>
  <cfset SESSION.errorMsg = "Unable to complete registration. Please try again.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<cfstoredproc procedure="dbo.sspUSRHobbySync" datasource="#this.datasource#">
  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in" dbvarname="@ai_userid"  value="#newUserID#">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in" dbvarname="@as_hobbyID" value="#FORM.hobby#">

  <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_result" variable="spHobbySyncResult">
  <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="out" dbvarname="@as_errmsg" variable="spHobbyErrMsg">
</cfstoredproc>

<cfset SESSION.successMsg = "Registration successful, please log in">
<cflocation url="login.cfm" addtoken="false">
