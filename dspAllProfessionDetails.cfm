

<cfset profSvc = createObject("component", "components.professions")>
<cfset qAllProfDetails = profSvc.getAverageExpSal()>

<cfdump var="#qAllProfDetails#">