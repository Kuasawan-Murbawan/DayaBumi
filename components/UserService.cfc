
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

  <!--- INSERT USER DATA --->
  <cffunction name="registerUser" access="public" returntype="struct">
    <cfargument name="name" type="string" required="true">
    <cfargument name="email" type="string" required="true">
    <cfargument name="passwdHash" type="string" required="true">
    <cfargument name="dob" type="any" required="true">
    <cfargument name="aboutMe" type="string" required="false" default="">
    <cfargument name="profID" type="numeric" required="true">
    <cfargument name="ic" type="string" required="true">
    <cfargument name="age" type="numeric" required="true">
    <cfargument name="gender" type="string" required="true">
    <cfargument name="contactMask" type="numeric" required="false" default="0">
    <cfargument name="expectedSal" type="numeric" required="false" default="0">
    <cfargument name="expYears" type="numeric" required="false" default="0">

    <cfset var newUserID = 0>
    <cfset var spResult = 0>
    <cfset var response = {}>

    <cfstoredproc procedure="dbo.sspUSRDataInsert">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_name"         value="#trim(arguments.name)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_email"        value="#trim(arguments.email)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_passwdhash"   value="#arguments.passwdHash#">
      <cfprocparam cfsqltype="CF_SQL_TIMESTAMP" type="in"  dbvarname="@adt_dob"         value="#parseDateTime(arguments.dob)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_aboutme"      value="#trim(arguments.aboutMe)#">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in"  dbvarname="@ai_profid"       value="#val(arguments.profID)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_ic"           value="#trim(arguments.ic)#">
      <cfprocparam cfsqltype="CF_SQL_SMALLINT"  type="in"  dbvarname="@asi_age"         value="#val(arguments.age)#">
      <cfprocparam cfsqltype="CF_SQL_CHAR"      type="in"  dbvarname="@aa_gender"       value="#trim(arguments.gender)#">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in"  dbvarname="@ab_contactmask"  value="#val(arguments.contactMask)#">
      <cfprocparam cfsqltype="CF_SQL_MONEY"     type="in"  dbvarname="@amn_expectedsal" value="#val(arguments.expectedSal)#">
      <cfprocparam cfsqltype="CF_SQL_NUMERIC"   type="in"  dbvarname="@an_expyears"     value="#val(arguments.expYears)#" scale="1">

      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_newuserid"  variable="newUserID">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_result"      variable="spResult">
    </cfstoredproc>

    <cfset response.userID = val(newUserID)>
    <cfset response.result = val(spResult)>
    <cfreturn response>
  </cffunction>

  <cffunction name="syncHobbies" access="public" returntype="struct">
    <cfargument name="userID" type="numeric" required="true">
    <cfargument name="hobbyIDList" type="string" required="false" default="">

    <cfset var spResult = 0>
    <cfset var spErrMsg = "">
    <cfset var response = {}>

    <cfstoredproc procedure="dbo.sspUSRHobbySync">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"  type="in"  dbvarname="@ai_userid"  value="#val(arguments.userID)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR" type="in"  dbvarname="@as_hobbyID" value="#trim(arguments.hobbyIDList)#">

      <cfprocparam cfsqltype="CF_SQL_INTEGER"  type="out" dbvarname="@ai_result"  variable="spResult">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR" type="out" dbvarname="@as_errmsg"  variable="spErrMsg">
    </cfstoredproc>

    <cfset response.result = val(spResult)>
    <cfset response.errMsg = spErrMsg>
    <cfreturn response>
  </cffunction>

  <!--- NEW IMPLEMENTATION: createObject --->
  <cffunction name="getFullBiodata2" access="public" returntype="struct">
    <cfargument name="userID" type="numeric" required="true">

    <cfset var qUser = queryNew("")>
    <cfset var qHobbies = queryNew("")>
    <cfset var data = {}>

    <cfstoredproc procedure="dbo.sspUSRDataSelect">
      <cfprocparam cfsqltype="CF_SQL_INTEGER" type="in" dbvarname="@ai_userid" value="#val(arguments.userID)#">
      <cfprocresult name="qUser"    resultset="1">
      <cfprocresult name="qHobbies" resultset="2">
    </cfstoredproc>

    <cfset data.user = qUser>
    <cfset data.hobbies = qHobbies>
    <cfreturn data>
  </cffunction>

  <cffunction name="getContactPreference" access="public" returntype="array">
    <cfargument name="contactMask" type="numeric" required="true">

    <cfscript>
      var contactsMatched = [];
      var mask = val(arguments.contactMask);

      for (var pref in APPLICATION.contactPrefs) {
        if (bitAnd(mask, pref.bit) GT 0) {
          contactsMatched.append(pref.label);
        }
      }

      return contactsMatched;
    </cfscript>
  </cffunction>

  <!--- UPDATE USER DATA --->
  <cffunction name="updateUserBiodata" returntype="struct">
    <cfargument name="userID"       type="numeric"  required="true">
    <cfargument name="name"         type="string"   required="true">
    <cfargument name="dob"          type="any"      required="true">
    <cfargument name="aboutMe"      type="string"   required="false" default="">
    <cfargument name="profID"       type="numeric"  required="true">
    <cfargument name="ic"           type="string"   required="true">
    <cfargument name="age"          type="numeric"  required="true">
    <cfargument name="gender"       type="string"   required="true">
    <cfargument name="contactMask"  type="numeric"  required="false" default="0">
    <cfargument name="expectedSal"  type="numeric"  required="false" default="0">
    <cfargument name="expYears"     type="numeric"  required="false" default="0">

    <cfset var spResult = 0>
    <cfset var response = {}>

    <cfstoredproc procedure="dbo.sspUSRDataUpdate">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in" dbvarname="@ai_userid"        value="#val(arguments.userID)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_name"         value="#trim(arguments.name)#">
      <cfprocparam cfsqltype="CF_SQL_TIMESTAMP" type="in"  dbvarname="@adt_dob"         value="#parseDateTime(arguments.dob)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_aboutme"      value="#trim(arguments.aboutMe)#">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in"  dbvarname="@ai_profid"       value="#val(arguments.profID)#">
      <cfprocparam cfsqltype="CF_SQL_NVARCHAR"  type="in"  dbvarname="@as_ic"           value="#trim(arguments.ic)#">
      <cfprocparam cfsqltype="CF_SQL_SMALLINT"  type="in"  dbvarname="@asi_age"         value="#val(arguments.age)#">
      <cfprocparam cfsqltype="CF_SQL_CHAR"      type="in"  dbvarname="@aa_gender"       value="#trim(arguments.gender)#">
      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="in"  dbvarname="@ab_contactmask"  value="#val(arguments.contactMask)#">
      <cfprocparam cfsqltype="CF_SQL_MONEY"     type="in"  dbvarname="@amn_expectedsal" value="#val(arguments.expectedSal)#">
      <cfprocparam cfsqltype="CF_SQL_NUMERIC"   type="in"  dbvarname="@an_expyears"     value="#val(arguments.expYears)#" scale="1">

      <cfprocparam cfsqltype="CF_SQL_INTEGER"   type="out" dbvarname="@ai_result"      variable="spResult">
    
    </cfstoredproc>

    <cfset response.result = val(spResult)>
    <cfreturn response>

  </cffunction>

<!--- DELETE USER DATA --->
  <cffunction name="deleteUserData" returntype="struct">
      <cfargument name="currentUserID" type="numeric" required="true">
      <cfargument name="hardDel" type="numeric" required="true">

    <cfset var spResult = 0>
    <cfset var response = {}>

      <cfstoredproc procedure="dbo.sspUSRDataDelete">
        <cfprocparam cfsqltype="CF_SQL_INTEGER" type="in" dbvarname="@ai_userid" value="#val(arguments.currentUserID)#">
        <cfprocparam cfsqltype="CF_SQL_BIT" type="in" dbvarname="@abt_harddel" value="#val(arguments.hardDel)#">
        <cfprocparam cfsqltype="CF_SQL_INTEGER" type="out" dbvarname="@ai_result" variable="spResult">
      </cfstoredproc>

    <cfset response.result = val(spResult)>
    <cfreturn response>
  </cffunction>

</cfcomponent>