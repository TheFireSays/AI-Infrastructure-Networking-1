# Cheat sheet: Lab 1: The GPU endpoint, by the numbers

Every command this lab uses, in the order you meet them. Run them in the codespace terminal, from the labs repository's top folder. The lab guide has what each result means.

## Part 1: Fill the staircase

```text
Here's a row from a datasheet: NVLink, 900 GB/s, bidirectional. Convert it to GB/s, one direction.
```

## Part 2: Your fabric as the endpoint sees it

```bash
make up
make check
docker exec clab-fabric-leaf1 show arp
docker exec clab-fabric-leaf2 show arp
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
docker exec clab-fabric-gpu1 ip link show eth1
docker exec clab-fabric-gpu1 ping -c 3 -M do -s 8972 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 3 -M do -s 8973 10.10.3.11
```

## Parts 3 and 4: Read the saved files

Read `data/topo-hgx-healthy.txt`, `data/topo-hgx-misplaced.txt` and `data/lspci-sample.txt`. On a real server, the same output comes from:

```bash
nvidia-smi topo -m
sudo lspci -vvv -d 15b3: | grep -E "^[0-9a-f]|LnkCap:|LnkSta:"
```

```text
What's the bandwidth of a PCIe Gen5 link at x16, and at x8, in GB/s one way? Can each carry a 400 Gb/s NIC at line rate?
```

## Part 5: Model size in bytes

```text
For 8B, 70B and 405B models: weights in bf16, training state at 16 bytes per parameter, and how many 80 GB GPUs each needs to serve and to train.
```

## Rules of thumb

- Gb/s ÷ 8 = GB/s. "Bidirectional" ÷ 2 = one way.
- PCIe Gen5: about 4 GB/s per lane one way; x16 ≈ 63 GB/s.
- bf16: billions of parameters × 2 = GB. Training: × 16.
- Ping payload + 28 = IP packet size.
