resource "aws_route53_record" "root_alias" {
  count = var.create_route53_records && var.create_root_domain_record ? 1 : 0

  zone_id = data.aws_route53_zone.domain[0].zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.public.dns_name
    zone_id                = aws_lb.public.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "wildcard_alias" {
  count = var.create_route53_records ? 1 : 0

  zone_id = data.aws_route53_zone.domain[0].zone_id
  name    = "*.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.public.dns_name
    zone_id                = aws_lb.public.zone_id
    evaluate_target_health = true
  }
}
