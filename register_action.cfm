<cfparam name="FORM.name" default="">
<cfparam name="FORM.email" default="">
<cfparam name="FORM.password" default="">
<cfparam name="FORM.confirmpassword" default="">
<cfparam name="FORM.dob" default="">
<cfparam name="FORM.aboutme" default="">
<cfparam name="FORM.profession" default="">
<cfparam name="FORM.hobby" default="">
<cfparam name="FORM.IC" default="">
<cfparam name="FORM.age" default="">
<cfparam name="FORM.gender" default="">
<cfparam name="FORM.contactpreference" default="0">
<cfparam name="FORM.expectedSal" default="0">
<cfparam name="FORM.expYears" default="0">

<!--- Block direct GET access or empty form submissions --->
<cfif CGI.REQUEST_METHOD EQ "GET" OR structIsEmpty(FORM)>
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- Required field validation --->
<cfif NOT len(trim(FORM.name))
   OR NOT len(trim(FORM.email))
   OR NOT len(trim(FORM.password))
   OR NOT len(trim(FORM.confirmpassword))
   OR NOT len(trim(FORM.IC))
   OR NOT len(trim(FORM.dob))
   OR NOT len(trim(FORM.gender))>
  <cfset SESSION.errorMsg = "All fields must be filled.">
  <cflocation url="register.cfm" addtoken="false">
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

<!--- Password confirmation check --->
<cfif compare(FORM.password, FORM.confirmpassword) NEQ 0>
  <cfset SESSION.errorMsg = "Passwords do not match.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- Hash password --->
<cfset hashedPassword = lCase(hash(trim(FORM.password), "SHA-256"))>

<!--- Build contact preference bitmask --->
<cfset contactMask = 0>
<cfloop list="#FORM.contactpreference#" index="bitVal">
  <cfif isNumeric(bitVal)>
    <cfset contactMask = bitOr(contactMask, val(bitVal))>
  </cfif>
</cfloop>

<!--- call UserService to insert user --->
<cfset userSvc = createObject("component", "components.UserService")>
<cfset insertRes = userSvc.registerUser(
  name        = FORM.name,
  email       = FORM.email,
  passwdHash  = hashedPassword,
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

<!--- Handle duplicate active email (-1) --->
<cfif insertRes.result EQ -1>
  <cfset SESSION.errorMsg = "This email is already registered.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- Handle unexpected insert failure --->
<cfif insertRes.result NEQ 1 OR insertRes.userID LTE 0>
  <cfset SESSION.errorMsg = "Unable to complete registration. Please try again.">
  <cflocation url="register.cfm" addtoken="false">
</cfif>

<!--- hobby sync when hobbies are submitted during registration --->
<cfif len(trim(FORM.hobby))>
  <cfset hobbyRes = userSvc.syncHobbies(userID = insertRes.userID, hobbyIDList = FORM.hobby)>
  <cfif hobbyRes.result EQ -1>
    <cfset SESSION.errorMsg = len(trim(hobbyRes.errMsg)) ? hobbyRes.errMsg : "Account created, but hobbies could not be saved.">
    <cflocation url="register.cfm" addtoken="false">
  </cfif>
</cfif>

<cfset SESSION.successMsg = "Registration successful, please log in.">
<cflocation url="login.cfm" addtoken="false">