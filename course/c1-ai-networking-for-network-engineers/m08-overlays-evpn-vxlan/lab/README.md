# Lab 8: One overlay network on your fabric

**Time:** about 1.5 hours. **Needs:** your lab codespace with the finished fabric (`make up`), and your AI calculator kit or the [by-hand worksheet](../../m00-start-here/lab/by-hand-worksheet.md).

This lab wraps [Lab 8A, VXLAN and EVPN](../../../../labs/06-vxlan-evpn/README.md) from the fabric. Follow its steps on the switches; this page adds the module's questions and the answer key.

## What

You'll put gpu2 (on leaf1) and gpu4 (on leaf2) in one Layer 2 network over the routed fabric, read the EVPN routes that make it work, look at a VXLAN packet on the wire, and find the MTU problem every overlay eventually has.

## Why

You'll meet overlays on the front end of every AI cluster, and on the back end of some multi-tenant GPU clouds. Building one on a fabric you already understand shows which parts are new and which are the same BGP you built in module 6.

## How

### Part 1: Predict, then make the leaves VTEPs

With the kit, before you start:

1. How many bytes does VXLAN add over IPv4? Over IPv6?
2. **By hand:** hosts in the overlay send 9,000-byte packets. What's the smallest underlay MTU that carries them? Does the lab's 9,100 leave room?

Then do Lab 8A parts 1 and 2.

### Part 2: EVPN

Do Lab 8A part 3. Then:

3. Before any host has talked, which route type do you see, and from which leaves?
4. What did you configure on the spines for EVPN, and what didn't you? Why?

### Part 3: Hosts and the wire

Do Lab 8A parts 4 and 5. Then:

5. After gpu2 pings gpu4, which route type appears, and what's the VTEP address in it?
6. In the capture, what are the outer source and destination addresses? Why those, and not gpu2's and gpu4's?
7. Run the ping a few times with a different payload size each time, and capture again. Does the outer UDP source port change? Why would it matter for ECMP if it never did?

### Part 4: MTU in the overlay

Do Lab 8A parts 6 and 7. Then:

8. Write the ticket a tenant would open for Part 6's failure, in their words.
9. In Part 7 the host was told `mtu=8950`. Would a hardware switch have told it? What would the tenant see instead?

Finish with `make reset`, so the next lab starts from the plain fabric.

## Answer key

1. 50 bytes over IPv4 (14 + 20 + 8 + 8). 70 over IPv6, whose header is 40 bytes instead of 20.
2. 9,050. Yes, 9,100 leaves 50 bytes to spare.
3. Type 3 (inclusive multicast) routes, one from leaf1 and one from leaf2, each naming its loopback as the VTEP for VNI 10100.
4. On the spines: the `l2vpn evpn` address family toward the leaves, so they pass EVPN routes on. Not configured: any VLAN, VNI or VTEP. The spines only route outer packets between loopbacks; the leaves do the encapsulation.
5. Type 2 (MAC/IP), with gpu4's MAC and VTEP 10.255.0.12, leaf2's loopback.
6. 10.255.0.11 to 10.255.0.12, leaf1's loopback to leaf2's. The underlay only knows how to route between leaves; the hosts' addresses are inside, in the inner packet.
7. No. Every ping from gpu2 to gpu4 gets the same source port, whatever its size, because the port is a hash of the inner headers (addresses, and ports when there are any), not of the payload, and ICMP has no ports. A different inner flow, such as a TCP connection with its own ports, can get a different port. If it never changed, every overlay flow between two leaves would hash onto one spine, and half the fabric would sit idle for overlay traffic.
8. Something like: "Large transfers between our two servers hang. Small requests and ping work. Nothing changed on our side."
9. Probably not: most switch chips drop an oversized packet without an ICMP message. The tenant would see the silent loss of Part 6: big transfers hang and nothing says why.
