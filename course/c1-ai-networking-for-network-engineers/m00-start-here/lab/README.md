# Lab 0: Open your lab

Course 1, module 0. **Needs:** a web browser and a free GitHub account. About 15 minutes. Goes with lecture 0.3.

## What

You'll open the lab that every module uses, start a four-switch SONiC fabric, and run two show commands on a switch to see that it works.

## Why

Every later lab starts from this fabric. Checking it now means a problem in a later lab is about that lab's topic, not your setup.

## How

### Step 1: Open the codespace

Every lab in all three courses runs in GitHub Codespaces: a Linux machine in the cloud that opens in your browser, with everything already installed. Nothing goes on your own computer.

1. Sign in to GitHub (a free account is enough).
2. Open the lab's direct link: https://codespaces.new/TheFireSays/AI-Infrastructure-Networking-1?quickstart=1
3. GitHub shows its *Create codespace* page with the course's settings already chosen. Press **Create new codespace**. If you already have one for this lab, the same page offers **Resume this codespace**; use it, so your work carries on.
4. Wait for the editor and terminal to open. The first start takes a few minutes while it downloads the switch image; later starts take seconds.

If the link doesn't open, go to the [labs repository](https://github.com/TheFireSays/AI-Infrastructure-Networking-1), click **Code**, then the **Codespaces** tab, then **Create codespace on main**. It's the same machine.

In the terminal at the bottom of the editor, check the machine:

<!-- on: codespace shell -->
```bash
bash course/c1-ai-networking-for-network-engineers/m00-start-here/lab/check_setup.sh
```

Every line ends in OK, MISSING or INFO, and the last line should say `Result: ready for Course 1.` The script installs nothing and changes nothing. If a line says MISSING, rebuild the codespace (**Ctrl+Shift+P**, then *Codespaces: Rebuild Container*).

### Step 2: Start the fabric

<!-- on: codespace shell -->
```bash
make up
```

`make up` starts two spines, two leaves and four hosts (gpu1 to gpu4), already configured. It takes a couple of minutes the first time.

```
       spine1          spine2
         |   \        /   |
         |     \    /     |
         |     /    \     |
       leaf1            leaf2
       /   \            /   \
    gpu1   gpu2      gpu3   gpu4
```

### Step 3: Look at leaf1

Open a shell on leaf1. You can also right-click leaf1 in the containerlab panel and choose **Attach shell**.

<!-- on: codespace shell -->
```bash
docker exec -it clab-fabric-leaf1 bash
```

Check the ports, then BGP:

<!-- on: leaf1 -->
```bash
show interfaces status
vtysh -c 'show bgp summary'
exit
```

On leaf1, Ethernet0 goes to spine1, Ethernet4 to spine2, Ethernet8 to gpu1 and Ethernet12 to gpu2. The other ports aren't cabled, so they show down.

1. Do Ethernet0, 4, 8 and 12 show **up** under both Oper and Admin?
2. In the BGP summary, what's under **State/PfxRcd** for spine1 and spine2?

The lab switches don't run LLDP, so `show lldp neighbors` returns nothing. The port list above is the cabling.

### Stop and come back

Two commands get you out of any mess: `make reset` puts the fabric back as it shipped, and `make down` stops it.

**Stop the codespace** when you finish a session (**Code**, **Codespaces**, the three dots, **Stop codespace**) so idle time doesn't use your free allowance: 120 core-hours a month, 60 hours of lab time on this 2-core machine. Your files survive a stop, but the fabric doesn't. Run `make save` before you stop and `make restore` when you come back, and your switches are as you left them.

A stopped codespace still uses **storage**: the free plan includes 15 GB-month, and a codespace's disk counts for every hour it exists, running or stopped. Check your usage in GitHub's billing settings. When you take a long break from the course, delete the codespace (the Codespaces list, the three dots, **Delete**) and create a new one when you come back; `make up` builds the fabric again in a few minutes. A delete removes your saved switch configs too, so copy any you want to keep first.

## What you should have at the end

A running codespace, and leaf1 showing four ports up and two BGP sessions with routes.

## Answer key

1. Yes: all four show `up` and `up`. A port that's admin up but oper down means a cabling or far-end problem; here, run `make reset`.
2. A number, 4 for each spine: the session is up (Established) and 4 prefixes came in. A word there, such as `Active` or `Idle`, means the session is down; run `make reset`.
