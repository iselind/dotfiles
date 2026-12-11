#!/usr/bin/env python3
"""Read-only queries against one cluster's Mimir, reached through a port-forward.

  mimir.py <port> firing
  mimir.py <port> usage [--namespace REGEX] [--previews]

Start the port-forward first, one port per cluster (see queries.md):
  kubectl --context <ctx> -n monitoring port-forward svc/mimir-query-frontend <port>:8080

`firing` lists the alerts firing now, from the ALERTS series: the complete list, unlike the
truncated Slack posts. `usage` prints, per namespace/container, the request and limit next to
the 7-day mean, p95 and peak, and the 14-day CPU throttling ratio, each as the maximum over
the container's pods. Run it with python3 -I. A 7-day CPU subquery can take a few minutes,
so give the command a long timeout or run it in the background.
"""
import argparse
import json
import sys
import urllib.parse
import urllib.request

TENANT = "corero-operations"  # the tenant that holds the cluster's metrics; the others are empty
PREVIEW = r'.*-pr-[0-9]+-.*'  # pod names of preview deployments


def query(port, expr):
    req = urllib.request.Request(
        f"http://localhost:{port}/prometheus/api/v1/query",
        data=urllib.parse.urlencode({"query": expr}).encode(),
        headers={"X-Scope-OrgID": TENANT},
    )
    with urllib.request.urlopen(req, timeout=290) as resp:
        return json.load(resp)["data"]["result"]


def firing(port):
    rows = set()
    for r in query(port, 'ALERTS{alertstate="firing"}'):
        m = r["metric"]
        rows.add((m.get("alertname", ""), m.get("namespace", ""), m.get("container", ""), m.get("pod", "")))
    for row in sorted(rows):
        print("\t".join(row))
    print(f"{len(rows)} firing", file=sys.stderr)


def usage(port, namespace, previews):
    sel = f'container!="", container!="POD", namespace=~"{namespace}"'
    if not previews:
        sel += f', pod!~"{PREVIEW}"'
    cpu = f"rate(container_cpu_usage_seconds_total{{{sel}}}[5m])"
    mem = f"container_memory_working_set_bytes{{{sel}}}"
    by = "by (namespace, container)"
    exprs = {
        "cpu_req_m": f'max {by} (kube_pod_container_resource_requests{{resource="cpu", {sel}}}) * 1000',
        "cpu_lim_m": f'max {by} (kube_pod_container_resource_limits{{resource="cpu", {sel}}}) * 1000',
        "cpu_mean_m": f"max {by} (avg_over_time({cpu}[7d:5m])) * 1000",
        "cpu_p95_m": f"max {by} (quantile_over_time(0.95, {cpu}[7d:5m])) * 1000",
        "cpu_peak_m": f"max {by} (max_over_time({cpu}[7d:5m])) * 1000",
        "throttle": f"max {by} (increase(container_cpu_cfs_throttled_periods_total{{{sel}}}[14d])"
                    f" / increase(container_cpu_cfs_periods_total{{{sel}}}[14d]))",
        "mem_req_Mi": f'max {by} (kube_pod_container_resource_requests{{resource="memory", {sel}}}) / 1048576',
        "mem_lim_Mi": f'max {by} (kube_pod_container_resource_limits{{resource="memory", {sel}}}) / 1048576',
        "mem_mean_Mi": f"max {by} (avg_over_time({mem}[7d])) / 1048576",
        "mem_p95_Mi": f"max {by} (quantile_over_time(0.95, {mem}[7d])) / 1048576",
        "mem_peak_Mi": f"max {by} (max_over_time({mem}[7d])) / 1048576",
    }
    table = {}
    for name, expr in exprs.items():
        for r in query(port, expr):
            key = r["metric"]["namespace"] + "/" + r["metric"]["container"]
            table.setdefault(key, {})[name] = float(r["value"][1])
    print(f'{"namespace/container":40}' + "".join(f"{k:>12}" for k in exprs))
    for key, v in sorted(table.items()):
        print(f"{key:40}" + "".join(f'{v[k]:12.2f}' if k in v else f'{"-":>12}' for k in exprs))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("port", type=int)
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("firing")
    u = sub.add_parser("usage")
    u.add_argument("--namespace", default=".+", help="regex on the namespace, default all")
    u.add_argument("--previews", action="store_true", help="include preview deployments")
    a = p.parse_args()
    if a.cmd == "firing":
        firing(a.port)
    else:
        usage(a.port, a.namespace, a.previews)


if __name__ == "__main__":
    main()
