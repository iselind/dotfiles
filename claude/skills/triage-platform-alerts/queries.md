# Querying Mimir for the triage

How `SKILL.md` reads alerts and usage. Everything here is read-only.

## Reaching a cluster's Mimir

Mimir has no public endpoint. Reach it with a port-forward, one port per cluster, started in the background with its PID saved so it can be stopped by that PID afterwards:

```bash
T=$CLAUDE_JOB_DIR/tmp   # or any scratch directory of your own
kubectl --context <ctx> -n monitoring port-forward svc/mimir-query-frontend 18101:8080 >$T/pf-<ctx>.log 2>&1 &
echo $! >$T/pf-<ctx>.pid
# ...queries...
kill $(cat $T/pf-<ctx>.pid)
```

- The contexts are the cluster names: `dev`, `md-dev`, `pm-dev`, `pi-dev`, `stage`, `production`. The `production` context needs the `production` AWS profile. When a login has expired, ask the user to run `! aws sso login ...` and do not work around it.
- Queries go to `http://localhost:<port>/prometheus/api/v1/query` with the header `X-Scope-OrgID: corero-operations`. Other tenant ids answer with an empty result, which looks like "no data".
- Stop every port-forward you started when you are done, by PID, and leave other people's alone.
- `kubectl top` does not work: the Metrics API is not installed. Mimir is the only source of usage.

## The script

`mimir.py` in this directory wraps the two queries the triage needs. Run it with `python3 -I`.

- `mimir.py <port> firing` lists the alerts firing now (alert name, namespace, container, pod) and counts them. It is the complete list, which the Slack posts are not.
- `mimir.py <port> usage [--namespace REGEX]` prints per `namespace/container`: request and limit, the 7-day CPU and memory mean, p95 and peak, and the 14-day throttling ratio, each as the maximum over the container's pods. Preview deployments are left out unless `--previews` is given.

The `usage` query over 7 days takes up to a few minutes for a whole cluster. A foreground command is cut off at two minutes, so run the clusters in parallel in the background, each with its own port, and read the output when they finish.

## Reading the numbers

- **Peaks are 5-minute rates and understate bursts.** The scrape interval is about a minute. A start-up burst shows as `max_over_time(rate(container_cpu_usage_seconds_total{...}[2m])[14d:1m])`, which in one case was 136m against 39m at 5 minutes. A container that has not restarted in the window shows no start-up burst at all: say so rather than treat its peak as the start-up need.
- **The throttling ratio is the better signal of whether a CPU limit is too low:** `increase(container_cpu_cfs_throttled_periods_total[14d]) / increase(container_cpu_cfs_periods_total[14d])`. Check it before proposing a lower CPU limit.
- **The mean says little about a CPU limit.** A limit has to cover bursts and the mean of a bursty container is a fraction of a percent of its peak.
- **Memory and CPU request/limit series are `kube_pod_container_resource_requests` and `kube_pod_container_resource_limits`** with `resource="cpu"` or `resource="memory"`. A container with no limit has no series there, and the over-provisioned alert joins on it, so such a container cannot fire it.
- **Preview deployments** have `-pr-<number>-` in the pod name. Exclude them with `pod!~".*-pr-[0-9]+-.*"`.
- **Environments differ.** Read each cluster separately. In one run `file-server` peaked at 54Mi in production and 9Mi in stage, so a maximum over the tier hides what a shared value has to fit.

## Judging an alert rule against the whole fleet

When a rule seems to fire for everything, count it before deciding the repositories are wrong. Take the request, limit, mean, p95 and peak for every container in every namespace, with `usage` without `--namespace`, in every cluster. Then count, per candidate rule, how many container and cluster pairs it fires for and how much of the unused request it covers. The same query evaluated in Mimir must return the same set as the count made on the collected numbers. A rule worth keeping fires for a small set that includes the containers known to be wrong.
