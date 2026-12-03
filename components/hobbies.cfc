
<cfcomponent displayname="hobbies" hint="to fetch hobbies stuff">

    <cffunction  name="getAllHobbies" returntype="query">

        <cfquery name="hobbies">
                SELECT iHOBBYID, vaHOBBYNAME, vaLocation 
                from dbo.USR_HOBBY WITH (NOLOCK)
        </cfquery>

        <cfreturn hobbies>

    </cffunction>

    <cffunction  name="getHobbyByUserID" returntype="query">
        <cfargument  name="userID" required="yes">

        <cfquery name="qUserHobbies">
            SELECT iHOBBYID
            FROM dbo.USR_HOBBYMAP WITH (NOLOCK)
            WHERE iUSERID=<cfqueryparam value="#val(userID)#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- this will return hobbyID only, not the name or details, so need to fetch hobbies table --->

        <cfset hobbyIdList = valueList(qUserHobbies.hobbyID)>

        <cfquery name="hobbiesDetails">
            SELECT iHOBBYID, vaHOBBYNAME, vaLocation
            FROM dbo.USR_HOBBY WITH (NOLOCK)
            WHERE iHOBBYID in (<cfqueryparam value="#hobbyIDList#" cfsqltype="CF_SQL_INTEGER" list="true">)
        </cfquery>

        <cfreturn hobbiesDetails>

    </cffunction>

    <cffunction  name="getHobbyByUserID2" returntype="query">
        <cfargument  name="userID" required="yes">

        <cfquery name="hobbiesDetails">
            SELECT u.iHOBBYID, h.vaHOBBYNAME, h.vaLocation
            FROM dbo.USR_HOBBY h WITH (NOLOCK)
            JOIN dbo.USR_HOBBYMAP u WITH (NOLOCK)
            ON h.iHOBBYID = u.iHOBBYID
            WHERE u.iUSERID = <cfqueryparam value="#userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfreturn hobbiesDetails>
    </cffunction>


</cfcomponent>