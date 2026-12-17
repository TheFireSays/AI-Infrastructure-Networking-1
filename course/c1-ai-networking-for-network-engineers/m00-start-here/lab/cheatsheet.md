# Cheat sheet: Lab 0: Open your lab

Every command this lab uses, in the order you meet them. Run the codespace commands in the codespace terminal, from the labs repository's top folder. The lab guide has what each result means.

## Step 1: Open the codespace

```bash
bash course/c1-ai-networking-for-network-engineers/m00-start-here/lab/check_setup.sh
```

## Step 2: Start the fabric

```bash
make up
```

## Step 3: Look at leaf1

```bash
docker exec -it clab-fabric-leaf1 bash
show interfaces status
vtysh -c 'show bgp summary'
exit
```

## Stop and come back

```bash
make reset
make down
make save
make restore
```
