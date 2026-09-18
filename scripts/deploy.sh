#!/usr/bin/env bash
set -euo pipefail

revision=${1:?Commit SHA required}
port=${2:?Host port required}
release=${3:?Release directory required}
[[ "$revision" =~ ^[0-9a-f]{40}$ && "$port" =~ ^[0-9]+$ ]]
cd "$HOME"
test -f homepick/.env
# Serialize deployments on the server as well as in GitHub Actions.
exec 9>homepick/deploy.lock
flock -w 300 9
docker load -i "$release/image.tar.gz"
rm -f "$release/image.tar.gz"

if docker container inspect homepick-previous >/dev/null 2>&1; then
  echo 'homepick-previous already exists; inspect the previous deployment first.' >&2
  exit 1
fi
had_previous=false
if docker container inspect homepick >/dev/null 2>&1; then
  docker stop --time 30 homepick
  docker rename homepick homepick-previous
  had_previous=true
fi

rollback() {
  echo 'Deployment failed; restoring the previous container.' >&2
  docker rm -f homepick >/dev/null 2>&1 || true
  if "$had_previous"; then
    docker rename homepick-previous homepick
    docker start homepick
  fi
}
trap rollback ERR
docker run -d --name homepick --restart unless-stopped \
  --env-file homepick/.env \
  -e SPRING_PROFILES_ACTIVE=prod -e SERVER_PORT=8080 \
  --log-opt max-size=10m --log-opt max-file=3 \
  -p "$port:8080" "homepick:$revision"

healthy=false
for attempt in {1..30}; do
  status=$(docker inspect --format '{{.State.Health.Status}}' homepick)
  if [ "$status" = healthy ]; then
    healthy=true
    break
  fi
  if [ "$status" = unhealthy ]; then
    break
  fi
  sleep 5
done
if ! "$healthy"; then
  echo 'Container failed its /login health check.' >&2
  false
fi
trap - ERR
if "$had_previous"; then
  docker rm homepick-previous
fi
echo "Deployed homepick:$revision successfully."
