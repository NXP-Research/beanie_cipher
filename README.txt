Copyright 2025 NXP
This work is licensed under a Creative Commons Attribution-ShareAlike 4.0 International License.
You should have received a copy of the license along with this work. 
If not, see <https://creativecommons.org/licenses/by-sa/4.0/>. 
===============================================================================================================================

Refrence hardware implementation for "BEANIE – A 32-bit Cipher for Cryptographic Mitigations against Software Attacks". The Verilog implementation of BEANIE consists of two independent files. In order for the Verilog files to simulate/synthesize properly, the appropriate design parameters must be set during synthesis/simulation. Valid values for these are described below.

tweakey.sv: 
	- The tweakey schedule, that outputs round keys given a master key and tweak.
	- `ROUNDS - number of rounds. Valid values: 4/5.
	- `N_KEYS - number of round keys to generate at output. Valid values: 4-10.
data_processing.sv:
	- For processing plaintext/ciphertexts given a set of round keys. Sometimes referred to as the beanie cipher in the paper.
	- `ROUNDS - number of rounds, where the final round R' is counted the same as other rounds. Valid values: 4/5.
	- `DECRYPTION - parametrizes for hardware which only supports decryption. Valid values: 0/1.
	- `MERGED - parametrizes for hardware which supports both encryption and decryption. Valid values: 0/1.
	- If both `MERGED and `DECRYPTION are set to 0, then the Verilog is parametrized for hardware which only supports encryption.	
