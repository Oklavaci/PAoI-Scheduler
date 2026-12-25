# PAoI-Scheduler

MATLAB simulation of packet scheduling over satellite passes. Ground nodes queue packets, send them when a satellite is visible, and the results are compared by Peak Age of Information (PAoI) and lost packets.

## Files

| File | Purpose |
|---|---|
| `try6.m` | Main simulation: age and priority based scheduling, with PAoI and packet loss plots |
| `try3.m` | Earlier version with random arrivals and plain FIFO service |
| `config.m` | Parameters: TLE file, ground stations, duration, sample time, queue and link capacity |
| `sat_schedule.m` | Computes satellite passes over the ground stations |
| `isAccesible.m` | Checks whether a time slot falls inside a pass |
| `Packet.m`, `PacketQueue.m` | Packet and fixed-size FIFO queue classes |
| `temp.m` | Separate estimate of relay battery lifetime |
| `sim_060625.m` | Older standalone version, kept for reference |
| `config/` | TLE files for several constellations and the ground station list |

## Usage

Requires MATLAB with support for `satelliteScenario` (Satellite Communications Toolbox or Aerospace Toolbox) and `gscatter` (Statistics and Machine Learning Toolbox).

1. Set the constellation and parameters in `config.m`.
2. Run `try6` from the repository folder.

`sim_060625.m` does not run as is: it expects a TLE file that is not included and an older output format of `sat_schedule`.
