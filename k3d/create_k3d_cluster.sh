#!/bin/bash

k3d cluster create mycl   --agents 2 --servers 1   --port "30001:30001@agent:*"
kubectl label node k3d-mycl-agent-0 role=agent
kubectl label node k3d-mycl-agent-1 role=agent
