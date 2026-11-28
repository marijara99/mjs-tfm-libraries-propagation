## SERVICES TABLE: RESULT OF EACH DEPLOYMENT

resource "aws_dynamodb_table" "services" {
  name         = "tfm-dev-services-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "service"
  range_key    = "deployed_at"

  attribute {
    name = "service"
    type = "S"
  }

  attribute {
    name = "deployed_at"
    type = "S"
  }
}

## LIBRARIES TABLE: EACH PUBLISHED VERSION

resource "aws_dynamodb_table" "libraries" {
  name         = "tfm-dev-libraries-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "library"
  range_key    = "published_at"

  attribute {
    name = "library"
    type = "S"
  }

  attribute {
    name = "published_at"
    type = "S"
  }
}

## CONSUMPTION TABLE: LIBRARY VERSIONS OF EACH SERVICE AND PAIRS UNDER REVIEW

resource "aws_dynamodb_table" "consumption" {
  name         = "tfm-dev-consumption-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "service"

  attribute {
    name = "service"
    type = "S"
  }
}

## PROPAGATIONS TABLE: HISTORY OF EACH PROPAGATION

resource "aws_dynamodb_table" "propagations" {
  name         = "tfm-dev-propagations-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "service"
  range_key    = "created_at"

  attribute {
    name = "service"
    type = "S"
  }

  attribute {
    name = "created_at"
    type = "S"
  }
}
