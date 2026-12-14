output "email_domain_id" {
  description = "The OCID of the email domain."
  value       = oci_email_email_domain.main.id
}

output "email_domain_name" {
  description = "The name of the email domain."
  value       = oci_email_email_domain.main.name
}

output "dkim_id" {
  description = "The OCID of the DKIM key."
  value       = oci_email_dkim.main.id
}

output "dkim_cname_record" {
  description = "The CNAME record to publish in DNS for DKIM (name and value)."
  value = {
    name  = oci_email_dkim.main.dns_subdomain_name
    value = oci_email_dkim.main.cname_record_value
  }
}

output "return_path_cname_record" {
  description = "The CNAME record to publish in DNS for the custom return path (name and value)."
  value = var.enable_return_path ? {
    name  = oci_email_email_return_path.main[0].dns_subdomain_name
    value = oci_email_email_return_path.main[0].cname_record_value
  } : null
}

output "approved_sender_ids" {
  description = "Map of approved sender email addresses to their OCIDs."
  value       = { for email, sender in oci_email_sender.main : email => sender.id }
}

output "smtp_endpoint" {
  description = "The SMTP submission endpoint for the region."
  value       = data.oci_email_configuration.main.smtp_submit_endpoint
}

output "http_submit_endpoint" {
  description = "The HTTPS submission endpoint for the region."
  value       = data.oci_email_configuration.main.http_submit_endpoint
}
