@EndUserText.label: 'Users'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_USERS_BAPI_DM'
@Metadata.allowExtensions: true

@UI: {
  headerInfo: { typeName: 'SAP User',
                typeNamePlural: 'SAP Users' }
}

define root custom entity zce_user_dm
{
      @UI.facet : [{ id: 'Information',
                     purpose: #STANDARD,
                     type: #IDENTIFICATION_REFERENCE,
                     label: 'Information',
                     position: 10 }]
      @UI       : { lineItem: [{ position: 10,    importance: #HIGH }],               identification: [{ position: 10 }],
       selectionField: [{ position: 10 }]       }
  key username  : xubname;
      @UI       : { lineItem: [{ position: 20,    importance: #HIGH }],               identification: [{ position: 20 }]           }
      firstname : ad_namefir;
      @UI       : { lineItem: [{ position: 30,    importance: #HIGH }],               identification: [{ position: 30 }]           }
      lastname  : ad_namelas;
      @UI       : { lineItem: [{ position: 40,    importance: #HIGH }],               identification: [{ position: 40 }]           }
      fullname  : ad_namtext;
}
