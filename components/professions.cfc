
<cfcomponent displayname="professions" hint="CF Component for profession">

    <cffunction  name="getAllProfessions" returntype="query">

        <cfquery name="allProfessions">
            SELECT iPROFID, vaPROFNAME 
            from dbo.USR_PROF WITH (NOLOCK)
            WHERE btACTIVE=1
        </cfquery>

        <cfreturn allProfessions>

    </cffunction>

    <cffunction  name="getProfessionByID" returntype="query">

        <cfargument  name="userID" required="yes">
        <cfquery name="qUser">
            SELECT iPROFID 
            FROM dbo.USR_DATA WITH (NOLOCK)
            WHERE iUSERID=<cfqueryparam value="#val(userID)#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfset profID = trim(qUser.iPROFID)>

        <cfquery name="professionDetails" >
            SELECT iPROFID, vaPROFNAME 
            FROM dbo.USR_PROF WITH (NOLOCK)
            WHERE iPROFID=<cfqueryparam value="#profID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfreturn professionDetails>

    </cffunction>

    <cffunction name="getAverageExpSal" returntype="query">
        <cfquery name="allProfessions">
            SELECT P.vaPROFNAME, AVG(U.mnEXPECTEDSAL) AS AVERAGE_SALARY
            FROM USR_DATA U WITH (NOLOCK)
            JOIN USR_PROF P WITH (NOLOCK)
            ON U.iPROFID=P.iPROFID
            GROUP BY P.vaPROFNAME
        </cfquery>

        <cfreturn allProfessions>
    </cffunction>

</cfcomponent>