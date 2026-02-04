output "api_gateway_url" {
  value = aws_apigatewayv2_stage.prod_stage.invoke_url
}

