# Cheat sheet: Lab 4: Inference traffic on the wire

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder. The lab guide has what each result means.

## Part 1: The KV cache on paper

KV bytes per token = 2 × layers × KV heads × head size × bytes per number

```text
KV cache per token and for 8,192 tokens, in bf16, for Llama 3 8B (32 layers), 70B (80 layers) and 405B (126 layers), all with 8 KV heads of size 128.
```

## Part 2: The decode budget

All-reduce time = alpha + 2(N − 1)/N × size ÷ bandwidth

```text
Llama 3 70B on 8 H100s, 8-way tensor parallel over 400G NICs, alpha 15 µs, 4,096-token conversations, no overlap. What is the largest batch that still gives every user 100 tokens per second?
```

```text
A DeepSeek-V3-shaped model, hidden size 7,168, top-8 routing, 58 MoE layers, expert parallel over 64 GPUs, bf16. With 16 tokens per GPU, how big is each GPU's dispatch and each message, how many all-to-alls per token step, and how long do they take in all on NVLink (alpha 5 µs, 450 GB/s) and over 400G NICs (alpha 15 µs, 50 GB/s)? Then the same with 256 tokens per GPU.
```

## Part 3: Small messages, big messages

```bash
make up
make check
make links SPEED=200M
docker exec clab-fabric-gpu1 ping -c 20 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 20 -q -s 8972 10.10.3.11
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=67M
make links DELAY=20ms LINK=leaf2-gpu3
docker exec clab-fabric-gpu1 ping -c 20 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 20 -q -s 8972 10.10.3.11
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=1M
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=67M
make links SPEED=200M
```

`make links SPEED=200M` sets every link back to 200 Mbit/s and takes the delay off.

## Part 4: Time a KV-cache transfer

```bash
make counters-clear
make traffic PATTERN=split SIZE=67M
make counters
```

`PATTERN=split` sends half of SIZE from gpu1 to gpu3 and the other half from gpu2 to gpu4, at the same time: one transfer over two NICs. Each flow log is also saved in `results/` (`flows-pair.csv`, `flows-split.csv`); open it in the browser to copy numbers to your worksheet.

```text
Time a 2.68 GB KV cache transfer at 90% of line rate over one 400G NIC and over eight. Then the same for a 131,072-token prompt of Llama 3 70B.
```

## Part 5 (optional): Routing and the bytes it moves

```text
Eight decode servers, 10 follow-up turns a second, each needing a 2.68 GB KV cache held by one server. With a random router, how many bytes a second cross the network if every miss is fetched? With 32 servers? With a cache-aware router that moves 5% of turns to balance load?
```
