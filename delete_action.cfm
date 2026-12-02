<cfif NOT structKeyExists(SESSION, "userID") OR val(SESSION.userID) LTE 0>
  <cfset SESSION.errorMsg = "Please log in first.">
  <cflocation url="login.cfm" addtoken="false">
</cfif>

<cfset currentUserID = val(SESSION.userID)>

<cfset userSvc = createObject("component", "components.UserService")>
<cfset deleteResult = userSvc.deleteUserData(
  currentUserID = val(currentUserID),
  hardDel       = 0
)>

<cfif val(deleteResult.result) LTE 0>
  <cfset SESSION.errorMsg = (val(deleteResult.result) EQ -1)
    ? "Database error while deleting account. Please try again."
    : "Account could not be updated or was already inactive.">
  <cflocation url="landing.cfm" addtoken="false">
</cfif>

<!--- Soft delete succeeded: clear session and send back to login --->
<cfset structClear(SESSION)>
<cfset SESSION.successMsg = "Your account has been deactivated.">
<cflocation url="login.cfm" addtoken="false">