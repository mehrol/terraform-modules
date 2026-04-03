#     bucket                      = "betternginxnightvik"        # your MinIO bucket
#     key                         = "dev/terraform.tfstate" # path inside bucket
#     region                      = "us-east-1"             # dummy value (MinIO ignores region)
    
# endpoints = {
#   s3 = "http://192.168.1.19"
# }

#     skip_credentials_validation = true
#     skip_region_validation      = true
#     skip_metadata_api_check     = true
#     skip_requesting_account_id  = true
#     force_path_style            = true



bucket         = "placeholder-bucket"        # your MinIO bucket
key            = "dev/terraform.tfstate"
region         = "ap-south-1"
encrypt        = true
