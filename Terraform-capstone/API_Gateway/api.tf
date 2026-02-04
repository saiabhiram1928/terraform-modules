resource "aws_apigatewayv2_api" "api_new" {
  name          = "test-api-v2"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "http_integration" {
  api_id               = aws_apigatewayv2_api.api_new.id
  integration_type     = "HTTP_PROXY"
  integration_uri      = "http://saiabhiram-tf-alb-1259794291.us-east-1.elb.amazonaws.com"
  integration_method   = "ANY"
  timeout_milliseconds = 3000
}
resource "aws_apigatewayv2_route" "default_route" {
  api_id    = aws_apigatewayv2_api.api_new.id
  route_key = "ANY /"
  target    = "integrations/${aws_apigatewayv2_integration.http_integration.id}"
}
resource "aws_apigatewayv2_stage" "prod_stage" {
  api_id      = aws_apigatewayv2_api.api_new.id
  name        = "test"
  auto_deploy = true
}
