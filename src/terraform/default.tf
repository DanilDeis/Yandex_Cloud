terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "0.159.0"
    }
  }
}
locals{
	folder_id = "b1garbp8efaa4106t438"
	cloud_id = "epd6amvjgk8ga6fm2p05"
}
provider "yandex" {
  folder_id = local.folder_id
  cloud_id = local.cloud_id
  service_account_key_file = "/Users/a1234/Documents/school_21/DevOps_11.ID_1220170-1/src/terraform/authorized_key.json"
  zone = "ru-central1-b"   
}