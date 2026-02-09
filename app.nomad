job "frigate" {
  datacenters = ["homelab"]
  type        = "service"

  group "frigate" {
    count = 1

    network {
      port "http" {
        static = 5000
      }
      port "rtsp" {
        static = 8554
      }
      port "webrtc" {
        static = 8555
      }
    }

    task "frigate" {
      driver = "docker"

      config {
        image = "ghcr.io/blakeblackshear/frigate@sha256:53f8f1ad79f9dde40223e57437bd8f917e01b1508faa80e64e9cdf9a379f8d36"
        ports = ["http", "rtsp", "webrtc"]
        runtime = "nvidia"
        privileged = true
        
        volumes = [
          "/etc/localtime:/etc/localtime:ro",
          "/opt/homelab/services/frigate/config.yml:/config/config.yml",
          "/mnt/storage/frigate/storage:/media/frigate",
          "/dev/bus/usb:/dev/bus/usb"
        ]

        shm_size = 2147483648 # 2GB
        

      }

      service {
        name = "frigate"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.frigate.rule=Host(`nvr.lab.sellingtron.com`)",
          "traefik.http.routers.frigate.entrypoints=websecure",
          "traefik.http.routers.frigate.tls.certresolver=letsencrypt",
        ]
        check {
          type     = "http"
          path     = "/"
          interval = "60s"
          timeout  = "15s"
        }
      }

      resources {
        cpu    = 2000
        memory = 4096
      }
    }
  }
}
