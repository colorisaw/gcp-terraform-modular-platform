terraform {
  backend "gcs" {
    bucket = "vitrine-tf-platform-261127-tfstate"
    prefix = "environments/dev"
  }
}

// forced deploy
