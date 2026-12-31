# Network segmentation

How the network is split up and what may talk to what, on a UniFi gateway with managed switches. VLAN IDs and addresses here are invented.

A home network has laptops, visitors' phones, cheap smart plugs and servers on it. On one flat network any of them can reach any other. Splitting them into VLANs (separate virtual networks on the same cables) lets the firewall decide.

## Segments

| VLAN | Name | Example subnet | What lives there |
|---|---|---|---|
| 110 | Management | `192.168.110.0/24` | Hypervisors, DNS, automation |
| 120 | Trusted | `192.168.120.0/24` | My own laptops and phones |
| 130 | Guest | `192.168.130.0/24` | Visitors, behind a captive portal |
| 140 | IoT | `192.168.140.0/24` | Smart home devices |

## Firewall policy

Each VLAN has its own firewall zone. Traffic between zones is blocked unless a policy allows it.

| From | To | Allowed | Why |
|---|---|---|---|
| Management | IoT | Yes | The home automation server controls devices |
| IoT | Management | The automation server only | Devices report their state to it |
| Trusted | Management | Yes | Administration is done from these devices |
| Guest | Any internal zone | No | Visitors get internet access only |
| IoT | Trusted or Guest | No | A compromised device stays in its zone |

Device discovery (mDNS) is relayed between trusted segments and left off for Guest and IoT. Without that step, IoT devices could still learn the names and services of servers the firewall stops them connecting to.

## Switch ports

A port's native VLAN is where untagged devices land. Tagged VLANs are the extra ones it carries for devices that label their own traffic.

Ports are named `ROLE-Device`, so the job of a port is clear before anyone unplugs it:

| Prefix | Meaning |
|---|---|
| `UPLINK-` | Link to another switch or the gateway |
| `TRUNK-` | Tagged VLANs to a hypervisor. Changing it breaks guest networking |
| `AP-`, `NAS-`, `IOT-` | Access point, storage, smart device |
| `FREE` | Nothing connected |

## Checking it works

Reading the rules shows what was intended. [`vlan-sweep.sh`](vlan-sweep.sh) shows what a machine on one VLAN can reach: run it from each segment and compare the result with the table above. It only finds hosts that answer, and does not scan ports.
