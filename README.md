
# Servarr Docker Auto-deploy

This project simplifies the deployment of a complete media stack **(Plex, Sonarr, Radarr, and Bazarr)** with all traffic routed through a WireGuard VPN. It is preconfigured for Hardlink support out of the box, ensuring efficient storage use and instant file moves.

## Prerequisites

Docker & Docker Compose installed.

A WireGuard .conf file from your VPN provider.
## Environment Variables

To run this project, you will need to add the following environment variables to your .env file

**Variable**|**Description**|**Example**
:-----:|:-----:|:-----:
**PUID**|User ID for file permissions|*1000*
**PGID**|Group ID for file permissions|*1000*
**MEDIA\_PATH**|The root folder for all your media|*C:/Media or /mnt/data*
**PLEX\_CLAIM**|Your Plex claim token|*claim-xxxxxxx*
**WG\_CONFIG**|Name of your WireGuard file|*wg0.conf*

Note that downloads are structured as so by default:

```
📁 Media
└─ 📁Completed
   ├─ 📁radarr
   └─ 📁sonarr
```
If you want to change this behavior you have to edit the docker-compose.yml and settings in sonarr/radarr > Download Clients > Transmission > Category: `Movies` for example.
## Installation


**1. Clone the Repository**
```bash
    git clone https://github.com/AJConnelly/Servarr-Stack.git
```
```bash
    cd Servarr-Stack
```
Create an empty .env file (this works on both Windows and Linux):
```bash
    echo > .env
```
**2. Prepare Your Environment**

Copy the template from below into .env and replace with your variables

Add your VPN config: Place your WireGuard .conf file into the ./wireguard-configs/ folder.
#### Example

```env
TZ=America/Chicago
PUID=1000
PGID=1000
MEDIA_PATH="/example/path/for/downloads"
LOCAL_NETWORK=192.168.1.0/24
PLEX_CLAIM="claim-********"
WG_CONFIG="example.conf"
```

**3. Start the Stack**
```bash
docker compose up -d
```

Both Sonarr, Radarr, and Prowlarr need to be configured with a username and password.


### Network Setup
Due to dockers internal DNS resolving to hostname:port will not work between continers, to fix this change `hostname` to `service-name` in both Sonarr and Radarr
Download Client Setup

In Sonarr and Radarr > Download Clients > ➕ Add Transmission
**Setting** |  *Value* 
 :-----:|:-----:
**Host:** | `transmission-wireguard`
**Port:** | `9091`

In Prowlarr Settings > Indexers > ➕ Add Indexer Proxy Flaresolverr
**Setting** |  *Value* 
 :-----:|:-----:
**Tags:**|`flaresolverr`
**Host**:|`http://flaresolverr:8191/`


In Prowlarr Settings > Apps:
**Setting** | *Value* 
 :-----:|:-----:
**Prowlarr Server**:| `http://prowlarr:9696`
**Radarr Server**:| `http://radarr:7878`
**Sonarr Server**:| `http://sonarr:8989`







#
Your final file structure should look like this. When adding new tv/movies make sure to add root path in sonarr and radarr.
```
📁 Media
├─ 📁completed
│  ├─ 📂radarr
│  └─ 📂sonarr
├─ 📁incomplete
├─ 📁media
│  ├─ 📂movies
│  └─ 📂tv
└─ 📂watch
```

## Acknowledgements - Source Repos
 
 - [Transmission-Wireguard Github](https://github.com/haugene/docker-transmission-wireguard)
 - [Linuxserver.io](https://docs.linuxserver.io/images-by-category/)
 - [Docker-Plex](https://github.com/linuxserver/docker-plex)
 - [Bazarr](https://github.com/linuxserver/docker-bazarr)
 - [Radarr](https://github.com/linuxserver/docker-radarr)
 - [Sonarr](https://github.com/linuxserver/docker-sonarr)
 - [Prowlarr](https://github.com/linuxserver/docker-prowlarr)
 - [Flaresolverr](https://github.com/FlareSolverr/FlareSolverr)

