
# Servarr Docker Auto-deploy

This is my project to make deploying a servarr stack running a Plex server, Sonarr, Radarr, and Bazarr (subtitles) running through a wireguard VPN as easy as possible for fresh installs. It comes with paths, preconfigured and working out of the box, but it does require some application config once up and running. 

## Environment Variables

To run this project, you will need to add the following environment variables to your .env file

`PUID`
`PGID`
`MEDIA_PATH`
`PLEX_CLAIM`
`WG_CONFIG`


## Installation

```bash
  
```

Both Sonarr, Radarr, and Prowlarr need to be configured with a username and password.

### Network Issues
Due to dockers internal DNS resolving to hostname:port will not work between continers, to fix this change "hostname" to "service-name" in both Sonarr and Radarr
```
⚙️ Settings
└─ Download Clients
   └─ ➕Transmission
      ├─ Host: transmission-wireguard
      └─ Port: 9091
```


After that go to Prowlarr and change these settings

```
⚙️ Settings
└─ Apps
   ├─ ➕Radarr
   │  ├─ Prowlarr Server: http://prowlarr:9696
   │  └─ Radarr Server: http://radarr:7878
   └─  ➕Sonarr
      ├─ Prowlarr Server: http://prowlarr:9696
      └─ Sonarr Server:http://sonarr:8989
```






#
Your final file structure should look like this. When adding new tv/movies make sure to add root path to sonarr and radarr.
```
📦 Media
├─ completed
│  ├─ radarr
│  └─ sonarr
├─ incomplete
├─ media
│  ├─ movies
│  └─ tv
└─ watch
```