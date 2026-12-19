terraform {
  required_version = ">= 1.5.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.0"
    }
  }
}

provider "openstack" {
  cloud = "my-openstack"
}

resource "openstack_compute_instance_v2" "music_app" {
  name              = "MusicGenreClassifier"
  flavor_id         = "0f55a22e-8d51-42c8-87b6-2f0ac27f49b9"
  key_pair          = "SKA-key"
  availability_zone = "nova"

  security_groups = [
    "default",
    "transistor-sg"
  ]

  network {
    uuid        = "6a69f855-8a2d-4994-baf0-ed4feedd897b"
    fixed_ip_v4 = "192.168.24.179"
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      block_device
    ]
  }

  metadata = {
    managed_by = "terraform"
  }
}

resource "openstack_blockstorage_volume_v3" "music_app_root" {
  region            = "RegionOne"
  size              = 40
  availability_zone = "nova"
  image_id          = "0481d3c7-5c6d-496e-a717-f572de8ba7bb"
  lifecycle {
    prevent_destroy = true
  }
}
