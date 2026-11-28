output "vpc_id" {
  value = aws_vpc.main.id
}

output "main_subnet_id" {
  value = aws_subnet.main.id
}

output "secondary_subnet_id" {
  value = aws_subnet.secondary.id
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}
