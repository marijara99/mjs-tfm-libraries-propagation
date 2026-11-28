variable "bucket_name" {
  description = "Name of the bucket that hosts the web; it is global, so it must be free in all of S3"
  type        = string
}

variable "source_dir" {
  description = "Folder with the web files, uploaded as they are"
  type        = string
}
