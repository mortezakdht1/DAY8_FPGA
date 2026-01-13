# FPGA Day 8 - Resonant Collinearity 

VHDL RTL + testbench for Advent of Code Day 8 (Resonant Collinearity).

Idea:
- Each antenna is a letter/digit on a 2D grid.
- Only antennas with the same character interact.
- For every pair of same-frequency antennas, there are two antinode points:
  P1 = A - (B-A)
  P2 = B + (B-A)
- If an antinode point is inside the map, it counts.
- Multiple pairs can generate the same point, so I count unique locations only.

This version is wired to the example map from the problem statement and the expected result is 14.

Files
- day8_resonant_collinearity.vhd
- tb_day8_resonant_collinearity.vhd

# Simulation
Run the testbench in Vivado. It prints ANTINODES and asserts ANTINODES = 14.

