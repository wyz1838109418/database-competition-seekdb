#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
date -Is
hostname
docker info --format 'DockerRootDir={{.DockerRootDir}}'
docker ps --filter "name=^/${CONTAINER}$" --format 'NAME={{.Names}}\nSTATUS={{.Status}}\nPORTS={{.Ports}}'
docker inspect "$CONTAINER" --format 'Health={{.State.Health.Status}} RestartCount={{.RestartCount}}
Image={{.Config.Image}}
MemoryBytes={{.HostConfig.Memory}} NanoCPUs={{.HostConfig.NanoCpus}}
{{range .Mounts}}Mount={{.Source}} -> {{.Destination}} RW={{.RW}}
{{end}}'
docker stats --no-stream --format 'CPU={{.CPUPerc}} Memory={{.MemUsage}}' "$CONTAINER"
