
variable "airflow_version" {
  description = "Airflow versions to deploy, defaults to AWS latest stable version (null)"
  type        = string
  default     = "latest"
}

resource "aws_mwaa_environment" "mwaa" {
  name = local.name

  execution_role_arn = aws_iam_role.exec.arn
  environment_class  = local.environment_class
  airflow_version    = var.airflow_version

  source_bucket_arn                = module.bucket.arn
  kms_key                          = module.kms.arn
  dag_s3_path                      = "dags"
  requirements_s3_path             = "config/requirements.txt"
  requirements_s3_object_version   = aws_s3_object.requirements.version_id
  plugins_s3_path                  = "config/plugins.zip"
  plugins_s3_object_version        = aws_s3_object.plugins.version_id
  startup_script_s3_path           = "config/startup.sh"
  startup_script_s3_object_version = aws_s3_object.startup.version_id
  weekly_maintenance_window_start  = var.weekly_maintenance_window_start

  max_workers    = var.max_workers
  min_workers    = var.min_workers
  max_webservers = var.max_webservers
  min_webservers = var.min_webservers
  schedulers     = var.schedulers

  airflow_configuration_options = local.airflow_configuration_options

  logging_configuration {
    dag_processing_logs {
      enabled   = true
      log_level = var.log_level == null ? "WARNING" : var.log_level
    }

    scheduler_logs {
      enabled   = true
      log_level = var.log_level == null ? "WARNING" : var.log_level
    }

    task_logs {
      enabled   = true
      log_level = var.log_level == null ? "INFO" : var.log_level
    }

    webserver_logs {
      enabled   = true
      log_level = var.log_level == null ? "WARNING" : var.log_level
    }

    worker_logs {
      enabled   = true
      log_level = var.log_level == null ? "WARNING" : var.log_level
    }

  }

  webserver_access_mode = var.webserver_access_mode

  network_configuration {
    security_group_ids = concat([aws_security_group.mwaa.id], var.security_groups)
    subnet_ids         = var.subnet_ids
  }

  tags = merge(
    local.primary_tags,
    {
      name = local.name
    }
  )

  depends_on = [
    aws_cloudwatch_log_group.mwaa
  ]

  timeouts {
    create = "4h"
    update = "4h"
    delete = "4h"

  }

}