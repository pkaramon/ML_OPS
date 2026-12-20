# outputs.tf

output "bucket_arns" {
  value = {
    "${var.regions[0]}" = module.s3_us_east_1.bucket_arn,
    "${var.regions[1]}" = module.s3_us_west_2.bucket_arn,
  }
}

output "bucket_regions" {
  value = {
    "${module.s3_us_east_1.bucket_id}" = var.regions[0],
    "${module.s3_us_west_2.bucket_id}" = var.regions[1],
  }
}


output "bucket_replication_status" {
  value = {
    "${module.s3_us_east_1.bucket_id}" = try("${aws_s3_bucket_replication_configuration.s3_us_east_1[0].rule[0].status} (source, replicates to ${var.regions[1]})", "Disabled"),
    "${module.s3_us_west_2.bucket_id}" = var.enable_replication ? "Enabled (destination, receives replicas from ${var.regions[0]})" : "Disabled",
  }
}
