
<cfparam  name="FORM.email" default="">
<cfparam  name="FORM.password" default="">

<!--- PREVENT DIRECT ACCESS --->
<cfif CGI.REQUEST_METHOD eq "GET" OR structIsEmpty(FORM)>
  <cfset SESSION.errorMsg="Please do not access the page directly, login lu">
  <cflocation  url="login.cfm" addtoken="false">
</cfif>

<!--- CHECK FOR MISSING FIELD --->
<cfif not structKeyExists(FORM, "email") OR NOT len(trim(FORM.email))
      OR NOT structKeyExists(FORM, "password") OR NOT len(trim(FORM.password))>

  <cfset SESSION.errorMsg="Please fill in all the field">
  <cflocation url="login.cfm" addtoken="false">
</cfif>

<!--- FETCH USER USING EMAIL --->

<cfquery name="qUser">
  SELECT iUSERID, vaEMAIL, vaNAME, vaPASSWDHASH  
  FROM dbo.USR_DATA WITH (NOLOCK)
  WHERE vaEMAIL=<cfqueryparam value="#trim(FORM.email)#" cfsqltype="CF_SQL_VARCHAR">
  AND btActive=1
</cfquery>

<cfset hashPw = lcase(hash(trim(FORM.password), "SHA-256"))>

<cfif qUser.recordCount EQ 1 AND compare(qUser.vaPASSWDHASH, hashPw) eq 0>

    <!--- TELL APPLICATION THAT THE USER IS LOGGED IN --->
    <cfset sessionRotate()>
    <cfset SESSION.isLoggedIn = true>
    <cfset SESSION.userID = qUser.iUSERID>
    <cfset SESSION.userName = qUser.vaNAME>
    <cfset SESSION.successMsg = "login successful, welcome #qUser.vaNAME#">
    <cflocation url="landing.cfm" addtoken="false">

    <cfelse>
      <cfset SESSION.errorMsg="Email or Password is incorrect.">
      <cflocation  url="login.cfm" addtoken="false">
</cfif>
