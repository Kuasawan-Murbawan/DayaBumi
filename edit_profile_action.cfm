<!--- PREVENT DIRECT ACCESS --->
<cfif CGI.REQUEST_METHOD EQ "GET" OR structIsEmpty(FORM) OR NOT structKeyExists(SESSION, "userID") OR val(SESSION.userID) LTE 0>  
  <cfset SESSION.errorMsg="Please do not access the page directly, login lu">
  <cflocation  url="login.cfm" addtoken="false">
</cfif>

 <!--- 1. DECLARE ALL VARIABLES AND SERVICE --->
<cfset currentUserID = val(SESSION.userID)>

<cfparam name="FORM.name" default="">
<cfparam name="FORM.dob" default="">
<cfparam name="FORM.aboutme" default="">
<cfparam name="FORM.profession" default="">
<cfparam name="FORM.IC" default="">
<cfparam name="FORM.age" default="">
<cfparam name="FORM.gender" default="">
<cfparam name="FORM.contactpreference" default="0">
<cfparam name="FORM.expectedSal" default="0">
<cfparam name="FORM.expYears" default="0">
<cfparam name="FORM.hobby" default="">

 <!--- 3. VALIDATE ALL INPUT FROM FORM --->

<!--- Required field validation --->
<cfif NOT len(trim(FORM.name))
   OR NOT len(trim(FORM.IC))
   OR NOT len(trim(FORM.dob))
   OR NOT len(trim(FORM.gender))>
  <cfset SESSION.errorMsg = "All fields must be filled.">
  <cflocation url="edit_profile.cfm" addtoken="false">
</cfif>

<!--- Date and profession validation --->
<cfif NOT isDate(FORM.dob)>
  <cfset SESSION.errorMsg = "Date of birth is invalid.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<cfif NOT isNumeric(FORM.profession) OR val(FORM.profession) LTE 0>
  <cfset SESSION.errorMsg = "Please select a valid profession.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- Build contact preference bitmask --->
<cfset contactMask = 0>
<cfloop list="#FORM.contactpreference#" index="bitVal">
  <cfif isNumeric(bitVal)>
    <cfset contactMask = bitOr(contactMask, val(bitVal))>
  </cfif>
</cfloop>


<!--- 4. IMPLEMENT UPDATE USING sspUSRDataUpdate --->
<cfset userSvc = createObject("component", "components.UserService")>
<cfset updateResult = userSvc.updateUserBiodata(
  userID      = currentUserID,
  name        = FORM.name,
  dob         = FORM.dob,
  aboutMe     = FORM.aboutme,
  profID      = val(FORM.profession),
  ic          = FORM.IC,
  age         = val(FORM.age),
  gender      = FORM.gender,
  contactMask = contactMask,
  expectedSal = val(FORM.expectedSal),
  expYears    = val(FORM.expYears)
)>

<!--- Handle Update failure --->\
<cfif updateResult.result NEQ 1>
  <cfset SESSION.errorMsg = "Unable to update user information. Please try again.">
  <cflocation url="edit_profile.cfm" addtoken="false">
</cfif>

<!--- Update Hobbies --->
<cfset hobbyResult = userSvc.syncHobbies(
  userID      = currentUserID,
  hobbyIDList = FORM.hobby
)>

<!--- TODO: unselect hobby will not unselect it in the database --->

<cfif hobbyResult.result EQ -1>
  <cfset SESSION.errorMsg = len(trim(hobbyResult.errMsg)) ? hobbyResult.errMsg : "Profile updated, but hobbies could not be synced.">
  <cflocation url="edit_profile.cfm" addtoken="false">
</cfif>

<!--- Success message --->
<cfset SESSION.successMsg = "Update successful">
<cflocation url="landing.cfm" addtoken="false">