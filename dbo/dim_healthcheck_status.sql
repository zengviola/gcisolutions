-- Create table: dbo.dim_healthcheck_status
CREATE TABLE dbo.novus_dim_healthcheck_status (
  healthcheck_status NVARCHAR (100),
  healthcheck_status_no INT,
  stow_status NVARCHAR (100),
  stow_status_no INT,
  healthcheck_status_short NVARCHAR (100),
  slicer_healthcheck_status NVARCHAR (100),
  slicer_healthcheck_status_no INT
);