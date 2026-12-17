# Capstone rubric

Part 1 is scored: five criteria, four points each, 20 in all. 14 or more is a pass. Score yourself before you open the sample answer. Parts 2 to 4 are pass or fail: `make grade STRICT=1` passes after each ticket, each ticket has its cause and evidence, the all-reduce time after each fix is back near your baseline (run it again if one run is far off), and the design note hands the fabric over with its last grade result and its baseline and final all-reduce times.

| Criterion | 4 | 2 | 0 |
| --- | --- | --- | --- |
| **Sizes** | Training state, compute per step and expert gradient bytes worked with steps shown, matching the sample to two figures | Two of the three right, or no steps shown | Missing, or off by more than a factor of two |
| **Server picture** | The server-to-server traffic for the chosen placement sketched, with the pattern named (ring, all-to-all) and the busiest pair given in GB/s | Sketched but not read: no pattern or busiest pair | Missing |
| **Placement decision** | One placement chosen, at least two rejected, each with the number that ruled it out, and each kind of traffic placed on NVLink or the fabric with a reason | Choice made, but rejections lack numbers, or every-layer traffic is left on the fabric without comment | No comparison |
| **Fabric requirements note** | One page covering ports and speeds, topology, oversubscription and the biggest risk, each tied to a number | Most items covered, but some not tied to numbers | Missing or more than two pages |
| **Stress tests** | The busy expert, the slower NIC and the faster GPUs each worked, with one sentence on whether they change the choice | One or two of the three | None |

Use 1 and 3 for answers between the columns. A note that a reader outside the course couldn't act on loses at least one point, however good the numbers.
