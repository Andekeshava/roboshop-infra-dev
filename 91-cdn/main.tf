# 1. CloudFront Distribution with ALB Origin
resource "aws_cloudfront_distribution" "alb" {
  aliases = ["${var.project}-cdn.${var.domain_name}"]
  enabled         = true
  comment         = "CloudFront distribution for ALB"

  origin {
    domain_name = "${var.project}-${var.environment}.${var.domain_name}"
    origin_id   = "${var.project}-${var.environment}.${var.domain_name}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only" # Use "http-only" if ALB lacks an HTTPS listener
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # 0
  ordered_cache_behavior {
    path_pattern     = "/images/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "${var.project}-${var.environment}.${var.domain_name}"

    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimised.id
  }

  # 1
  ordered_cache_behavior {
    path_pattern     = "/videos/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "${var.project}-${var.environment}.${var.domain_name}"

    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimised.id
  }

  default_cache_behavior {
    target_origin_id       = "${var.project}-${var.environment}.${var.domain_name}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    compress               = true

    cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations = ["US", "IN", "GB", "DE"]
    }
  }

  # Use cloudfront_default_certificate = true if not using a custom domain
  viewer_certificate {
    acm_certificate_arn      = data.aws_ssm_parameter.certificate_arn.value
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

resource "aws_route53_record" "cdn" {
  zone_id = var.zone_id
  name    = "${var.project}-cdn.${var.domain_name}" # roboshop-cdn.jkrdigital.store
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.alb.domain_name
    zone_id                = aws_cloudfront_distribution.alb.hosted_zone_id
    evaluate_target_health = true
  }
  allow_overwrite = true
}