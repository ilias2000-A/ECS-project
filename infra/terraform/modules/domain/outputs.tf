output "certificate_arn" {
  description = "ARN of the validated ACM certificate"
  value       = aws_acm_certificate_validation.main.certificate_arn
}

output "certificate_domain_name" {
  description = "Domain name covered by the ACM certificate"
  value       = aws_acm_certificate.main.domain_name
}
