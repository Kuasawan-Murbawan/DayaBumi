<cfset userSvc = createObject("component", "components.UserService")>
<cfset fullBiodata = userSvc.getFullBiodata2(SESSION.userID)>
<cfset qUser = fullBiodata.user>
<cfset qHobbies = fullBiodata.hobbies>
<cfset selectedContacts = userSvc.getContactPreference(qUser.bCONTACTMASK)>

<cfset maskVal = (isQuery(qUser) && qUser.recordCount GT 0) ? val(qUser.bCONTACTMASK) : 0>

<html>

<head>
  <meta charset='utf-8'>
  <meta name='viewport' content='width=device-width, initial-scale=1'>
  <title>Landing Page</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
    integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
</head>

<body class="bg-light">
  <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
      <cfoutput>
        <span class="navbar-brand mb-0 h1">Biodata Portal - #encodeForHTML(SESSION.userName)#</span>
      </cfoutput>
      <div class="ml-auto">
        <a href="edit_profile.cfm" class="btn btn-outline-light btn-sm px-4">Edit Profile</a>
        <a href="logout.cfm" class="btn btn-outline-light btn-sm ml-3 px-4">Logout</a>

      </div>
    </div>
  </nav>

  <div class="container my-4">
    <cfif structKeyExists(SESSION, "successMsg" ) && len(trim(SESSION.successMsg))>
      <cfoutput>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
          #encodeForHTML(SESSION.successMsg)#
          <button type="button" class="close" data-dismiss="alert" aria-label="Close">
            <span aria-hidden="true">&times;</span>
          </button>
        </div>
      </cfoutput>
      <cfset structDelete(SESSION, "successMsg" )>
    </cfif>
    <div class="row">
      <div class="col-lg-7 mb-4">
        <div class="card shadow-sm mb-4">
          <div class="card-header font-weight-bold">Biodata &amp; Profession</div>
          <div class="card-body">
            <cfif isQuery(qUser) && qUser.recordCount GT 0>
              <cfset profLabel=(isQuery(qUser) && qUser.recordCount GT 0 && len(trim(qUser.vaPROFNAME))) ? qUser.vaPROFNAME : "Not specified">
                <cfoutput>
                  <dl class="row mb-0">
                    <dt class="col-sm-4">Name</dt>
                    <dd class="col-sm-8">#encodeForHTML(qUser.vaNAME)#</dd>

                    <dt class="col-sm-4">Email</dt>
                    <dd class="col-sm-8">#encodeForHTML(qUser.vaEMAIL)#</dd>

                    <dt class="col-sm-4">IC</dt>
                    <dd class="col-sm-8">#encodeForHTML(qUser.vaIC)#</dd>

                    <dt class="col-sm-4">Date of Birth</dt>
                    <dd class="col-sm-8">#encodeForHTML(dateFormat(qUser.dtDOB, "yyyy-mm-dd"))#</dd>

                    <dt class="col-sm-4">Age / Gender</dt>
                    <dd class="col-sm-8">#encodeForHTML(qUser.siAGE)# / #encodeForHTML(qUser.aGENDER)#</dd>

                    <dt class="col-sm-4">Profession</dt>
                    <dd class="col-sm-8">#encodeForHTML(profLabel)#</dd>

                    <dt class="col-sm-4">About Me</dt>
                    <dd class="col-sm-8 mb-0">#encodeForHTML(qUser.vaABOUTME)#</dd>
                  </dl>
                </cfoutput>
                <cfelse>
                  <p class="text-muted mb-0">No biodata record found.</p>
            </cfif>
          </div>
        </div>

        <div class="card shadow-sm">
          <div class="card-header font-weight-bold">Contact Preferences</div>
          <div class="card-body">
            <cfif arrayLen(selectedContacts) GT 0>
              <cfoutput>
                <div class="mb-2">
                  <cfloop array="#selectedContacts#" item="prefLabel">
                    <span class="badge badge-info p-2 mr-1 mb-1">#encodeForHTML(prefLabel)#</span>
                  </cfloop>
                </div>
              </cfoutput>
              <cfelse>
                <p class="text-muted mb-2">No contact channels selected.</p>
            </cfif>

            <cfoutput>
              <div class="small text-muted">
                Mask: <code>#encodeForHTML(maskVal)#</code> |
                Binary: <code>#encodeForHTML(formatBaseN(maskVal, 2))#</code>
              </div>
            </cfoutput>
          </div>
        </div>
      </div>

      <div class="col-lg-5 mb-4">
        <div class="card shadow-sm">
          <div class="card-header font-weight-bold">Hobbies</div>
          <cfif isQuery(qHobbies) && qHobbies.recordCount GT 0>
            <ul class="list-group list-group-flush">
              <cfoutput query="qHobbies">
                <li class="list-group-item d-flex justify-content-between align-items-center">
                  <span>#encodeForHTML(qHobbies.vaHOBBYNAME)#</span>
                  <span class="badge badge-light border">#encodeForHTML(qHobbies.vaLOCATION)#</span>
                </li>
              </cfoutput>
            </ul>
            <cfelse>
              <div class="card-body">
                <p class="text-muted mb-0">No hobbies listed.</p>
              </div>
          </cfif>
        </div>

        <div class="card shadow-sm mt-4">
            <a href="delete_action.cfm" class="btn btn-danger px-4" onclick="return confirm('Are you sure?');">
            Deactivate My Account
            </a>
      </div>
    </div>
  </div>


  <script src="https://cdn.jsdelivr.net/npm/jquery@3.5.1/dist/jquery.slim.min.js"
    integrity="sha384-DfXdz2htPH0lsSSs5nCTpuj/zy4C+OGpamoFVy38MVBnE+IbbVYUew+OrCXaRkfj"
    crossorigin="anonymous"></script>
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
    integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
    crossorigin="anonymous"></script>

</body>

</html>