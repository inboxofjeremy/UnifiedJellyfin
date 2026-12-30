# Unified Jellyfin

A single Jellyfin-compatible front end for the three existing media servers:

- **Plexy** — Silo: `https://silo.nimrod.to`
- **Binge** — Silo: `https://bmsilo1.appboxmanager.xyz`
- **Void** — Jellyfin: `https://jellyfin.voidmedia.co.uk`

This deployment packages the upstream [Jellyswarrm](https://github.com/LLukas22/Jellyswarrm) server. It indexes the connected libraries and presents them as one Jellyfin server. Duplicate movies, series, seasons and episodes are merged by provider IDs; playback versions remain selectable.

## Important design choices

- **Redirect playback:** media bytes go from the original media server to the playback device. Railway handles the unified Jellyfin API and library index, not the large video streams.
- **Persistent index:** mount a Railway Volume at `/app/data`. This stores the database, configuration and catalog cache.
- **Daily refresh:** Jellyswarrm maintains its index using server change notifications and cache refreshes. It does not require a daily full library rescan.
- **No artwork/media mirroring:** this service does not download or mirror the original media files.
- The separate `Kidsmovies` project is not used or modified.

## Deploy on Railway

1. Create a Railway project and deploy this GitHub repository.
2. Set the service's **Builder** to Dockerfile (Railway detects the root `Dockerfile`).
3. Add a persistent Volume mounted at **`/app/data`**. Do this before relying on the service; otherwise its database/configuration can be lost on redeploy.
4. Add these Railway Variables:

   | Variable | Value |
   |---|---|
   | `JELLYSWARRM_USERNAME` | Choose an admin username |
   | `JELLYSWARRM_PASSWORD` | Choose a long, unique password |
   | `JELLYSWARRM_DEDUPLICATE_MEDIA` | `true` |
   | `JELLYSWARRM_MERGE_LIBRARIES` | `true` |
   | `JELLYSWARRM_CATALOG_CACHE_DISK_MB` | `0` |
   | `JELLYSWARRM_CATALOG_CACHE_SIZE_MB` | `64` |

   Do not use the example/default admin password from upstream documentation.
5. Generate a Railway public domain for the service. The app listens on Railway's assigned `PORT`.
6. On the Free plan, keep the disk catalog cache disabled (`0`) because the included volume is only 0.5 GB. The 64 MiB listing-cache setting is a conservative starting point, not a guarantee that a combined library of this size fits within the 0.5 GB RAM limit. The SQLite database, in-memory library copies and active scans also consume resources.
7. Open `https://YOUR-DOMAIN/ui` and sign in with the admin credentials above.

## Add the three source servers

In the Jellyswarrm admin UI, open **Servers → Add server**. Add each endpoint using the Jellyfin-compatible listener address, not the normal Silo web/API listener. Silo's default Jellyfin-compatible port is **8096** and that listener uses plain HTTP. The example addresses below assume that port is reachable from Railway:

| Display name | Server URL | Streaming |
|---|---|---|
| Plexy | `http://silo.nimrod.to:8096`* | **Redirect** |
| Binge | `http://bmsilo1.appboxmanager.xyz:8096`* | **Redirect** |
| Void | `https://jellyfin.voidmedia.co.uk` | **Redirect** |

Silo exposes a documented Jellyfin-compatibility API. For a PIN-protected Silo profile, its Jellyfin sign-in contract uses the profile-qualified username `account#Profile` and the account password with the profile PIN appended as `password#PIN`. Use the exact account/profile values for each Silo server. Do not put credentials in this repository or in a GitHub file.

For Void, use the Jellyfin username and password.

Jellyswarrm's user setup links the existing accounts from each server to one local Jellyswarrm user. Link the Plexy, Binge and Void account mappings to the same local user so the unified client sees all three libraries.

*If the Silo host exposes port 8096 publicly, use the HTTP address shown. If its administrator has placed the Jellyfin listener behind a separate HTTPS reverse-proxy hostname, use that hostname instead. Silo's compatibility listener must also be enabled in Admin → Integrations → Compatibility. The normal HTTPS web address on port 443 may point to Silo's native API and will not necessarily route Jellyfin API requests. Because the compatibility listener is HTTP by default, do not send account passwords over an untrusted public network; use a properly configured HTTPS reverse proxy. You do not have admin access to these Silo servers, so this enablement/exposure requirement may need the server owner.

**Compatibility note:** Silo documents a supported subset of Jellyfin 12.1, not the entire Jellyfin API. Jellyswarrm is designed for Jellyfin servers. The Silo endpoints are therefore a compatibility integration that must be confirmed against the running services; an endpoint accepting a login does not by itself prove every browse and playback operation works. If a server reports offline or fails indexing, keep its credentials private and share the relevant error text only.

## Install in a Jellyfin-compatible app

After the source servers are connected and indexed, use the Railway public URL as the server address in the client. Sign in with the local Jellyswarrm user created in its UI.

## Playback and bandwidth

Use **Redirect** for all three backends. In this mode, the client must be able to reach the source server directly. Do not switch to Proxy for normal playback: Proxy relays media through Railway and can consume substantial bandwidth.

## License and upstream

This repository is a deployment wrapper around the upstream Jellyswarrm container image, not a copy of its source. Jellyswarrm is GPL-2.0; see the [upstream project](https://github.com/LLukas22/Jellyswarrm) and its license. The upstream project and Silo compatibility documentation are linked here for attribution and operational reference.
