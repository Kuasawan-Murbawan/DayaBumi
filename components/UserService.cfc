
<cfcomponent>

  <!--- OLD IMPLEMENTATION: cfinvoke --->
  <cffunction  name="getFullBiodata" returntype="query">
    <cfargument  name="userID" required="yes">

    <cfquery name="userDetails">
      SELECT * 
      FROM dbo.USR_DATA
      WHERE iUSERID = <cfqueryparam value="#val(userID)#" cfsqltype="cf_sql_integer">
    </cfquery>

    <cfreturn userDetails>
  </cffunction>

<!--- NEW IMPLEMENTATION: use createObject (service) and Stored Procedure --->
  <cffunction name="getFullBiodata2" returntype="struct" access="public">
    <cfargument name="userID" required="yes">

    <cfset var qUser = queryNew("")>
    <cfset var qHobbies = queryNew("")>
    <cfset var data = {}>

    <cfstoredproc procedure="dbo.sspUSRDataSelect">
      <cfprocparam cfsqltype="CF_SQL_INTEGER" type="in" dbvarname="@ai_userid" value="#arguments.userID#">
      <cfprocresult name="qUser" resultset="1">
      <cfprocresult name="qHobbies" resultset="2">
    </cfstoredproc>

    <cfset data.user = qUser>
    <cfset data.hobbies = qHobbies>
    <cfreturn data>
  </cffunction>

  <cffunction name="getContactPreference" returntype="array">
    <cfargument  name="contactMask" required="yes">

    <cfscript>
      var contactsMatched = [];
      var mask = val(arguments.contactMask);

      for (var pref in APPLICATION.contactPrefs){
        if(bitAnd(mask, pref.bit) gt 0){
          contactsMatched.append(pref.label)
        }
      }

      return contactsMatched;

    </cfscript>
  </cffunction>

</cfcomponent>