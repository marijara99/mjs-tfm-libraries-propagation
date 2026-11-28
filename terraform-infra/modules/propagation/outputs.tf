output "arn" {
  description = "ARN of the state machine, to grant permission to start it"
  value       = aws_sfn_state_machine.this.arn
}
