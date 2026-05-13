CREATE
OR ALTER VIEW dwh__vw_novus_dim_labour_activity AS SELECT DISTINCT
  LabourActivityCode,
  LabourActivityDescription,
  LabourActivityType,
  kpi_ref_LabourActivityCodes.WorkPackageID,
  kpi_ref_WorkPackages.WorkPackageCode,
  kpi_ref_WorkPackages.WorkPackageCategory
FROM
  kpi_ref_LabourActivityCodes
  LEFT JOIN kpi_ref_WorkPackages ON kpi_ref_LabourActivityCodes.WorkPackageID = kpi_ref_WorkPackages.WorkPackageID
  GO