
from SmallScaleAES import SmallScaleAES
import InverseSBOX
import time
from typing import List, Dict

plaintext = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
master_key = [0xF, 0xE, 0xD, 0xC,0xB,0xA,0x9,0x8,0x7,0x6,0x5,0x4,0x3,0x2,0x1,0x0]
ciphertext = [6, 0, 9, 11, 6, 2, 2, 7, 11, 10, 3, 9, 3, 8, 0, 3]

def ex_1(aes):
	""" 
	brute force the upper 24 bits of the key 
	takes ~6.78 seconds
	would take 2^40 times longer to brute force the whole key
	"""
	known_key = [0x9,0x8,0x7,0x6,0x5,0x4,0x3,0x2,0x1,0x0]
	tic = time.perf_counter()
	for i0 in range(0xF, -1, -1):
		for i1 in range(0xF, -1, -1):
			for i2 in range(0xF, -1, -1):
				for i3 in range(0xF, -1, -1):
					for i4 in range(0xF, -1, -1):
						for i5 in range(0xF, -1, -1):
							upper = [i0, i1, i2, i3, i4, i5]
							print(upper + known_key)
							aes.Encrypt(plaintext, upper + known_key)
							
							ct = aes.m_Data.copy()
							if ct == ciphertext:
								print(f"found key: {upper + known_key}")
								print(f"master key: {master_key}")
								toc = time.perf_counter()
								exec_time = toc - tic
								print(f"took {exec_time:.6f} seconds")
								return

def ex_2(aes):
	fault = [0xF, 0x0, 0x0, 0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0]
	"""
	SR*(10,4,4,4)
	Fault during 8th round before key addition, at the most significant nibble (bits 63 - 59)
	"""
	pass

def ex_3(aes):
	tic = time.perf_counter()
	data = [0x0, 0x0, 0x0, 0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0]
	key = [0xF, 0xE, 0xD, 0xC,0xB,0xA,0x9,0x8,0x7,0x6,0x5,0x4,0x3,0x2,0x1,0x0]
	aes.Encrypt(data, key)
	cipher_text = aes.m_Data.copy()

	f_round = 8
	fault = [0xF, 0x0, 0x0, 0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0,0x0]
	aes.EncryptWithFault(data, key, f_round, fault)
	faulty_cipher_text = aes.m_Data.copy()

	ind1 = [0, 13, 10, 7]
	ind2 = [12, 9, 6, 3]
	ind3 = [8, 5, 2, 15]
	ind4 = [4, 1, 14, 11]

	# find key candidates 
	cand1 = f(cipher_text, faulty_cipher_text, [2, 1, 1, 3], ind1)
	cand2 = f(cipher_text, faulty_cipher_text, [3, 2, 1, 1], ind2)
	cand3 = f(cipher_text, faulty_cipher_text, [1, 3, 2, 1], ind3)
	cand4 = f(cipher_text, faulty_cipher_text, [1, 1, 3, 2], ind4)

	# concat candidates to last-round-key candidate
	# print(cand1) # => ind1
	# print(cand2) # => ind2
	# print(cand3) # => ind2
	# print(cand4) # => ind3

	print(len(cand1), len(cand2), len(cand3), len(cand4))
	print(len(cand1) * len(cand2) * len(cand3) * len(cand4))
	
	ctr = 0
	for c1 in cand1:
		for c2 in cand2:
			for c3 in cand3:
				for c4 in cand4:
					ctr += 1
					key = [0 for _ in range(16)]
					for c, i in zip(c1, ind1):
						key[i] = c
					for c, i in zip(c2, ind2):
						key[i] = c
					for c, i in zip(c3, ind3):
						key[i] = c
					for c, i in zip(c4, ind4):
						key[i] = c
					print(ctr, key)
					mkey = aes.ReverseKeySchedule(key, f_round)
					aes.Encrypt(data, mkey)
					if cipher_text == aes.m_Data:
						print(f"Found key: {key}")
						toc = time.perf_counter()
						exec_time = toc - tic
						print(f"took {exec_time:.6f} seconds")
						return
					

def g_mul_4(x, y):
	if (x > 15 or y > 15):
		exit(0)
	xy = 0
	while y:
		if y & 1:
			xy = xy ^ x
		if x & 0x8:
			x = (x << 1) ^ 0x13
		else:
			x <<= 1
		y >>= 1

	return xy

def f(y, y_, coeff_d, indices):
	S_inv = InverseSBOX.InverseSBOX(4)
	candidates = []

	for delta in range(1, 16):
		for k0 in range(16):
			tmp0 = y[indices[0]] ^ k0
			tmp0 = S_inv[tmp0]
			tmp0_ = y_[indices[0]] ^ k0
			tmp0_ = S_inv[tmp0_]

			if g_mul_4(delta, coeff_d[0]) != tmp0 ^ tmp0_:
				continue

			for k1 in range(16):
				tmp1 = y[indices[1]] ^ k1
				tmp1 = S_inv[tmp1]
				tmp1_ = y_[indices[1]] ^ k1
				tmp1_ = S_inv[tmp1_]

				if g_mul_4(delta, coeff_d[1]) != tmp1 ^ tmp1_:
					continue

				for k2 in range(16):
					tmp2 = y[indices[2]] ^ k2
					tmp2 = S_inv[tmp2]
					tmp2_ = y_[indices[2]] ^ k2
					tmp2_ = S_inv[tmp2_]

					if g_mul_4(delta, coeff_d[2]) != tmp2 ^ tmp2_:
						continue

					for k3 in range(16):
						tmp3 = y[indices[3]] ^ k3
						tmp3 = S_inv[tmp3]
						tmp3_ = y_[indices[3]] ^ k3
						tmp3_ = S_inv[tmp3_]

						if g_mul_4(delta, coeff_d[3]) != tmp3 ^ tmp3_:
							continue

						candidates.append((k0, k1, k2, k3))
	
	return candidates

"""
def eq_1(cipher_text, faulty_cipher_text):
	S_inv = InverseSBOX(4)

	candidates = [[[] for _ in range(16)] for _ in range(16)]

	for delta1 in range(1, 16):
		for key1 in range(16):
			A1 = cipher_text[0] ^ key1
			A1 = S_inv[A1]

			A1_ = faulty_cipher_text[0] ^ key1
			A1_ = S_inv[A1_]

			if 2 * delta1 == A1 ^ A1_: # <----------------------
				candidates[delta1][0].append(key1)

		if not candidates[delta1][0]:
			continue

		for key14 in range(16):
			A14 = cipher_text[13] ^ key14
			A14 = S_inv[A14]

			A14_ = faulty_cipher_text[13] ^ key14
			A14_ = S_inv[A14_]

			if delta1 == A14 ^ A14_: 
				candidates[delta1][13].append(key14)

		if not candidates[delta1][13]:
			continue

		for key11 in range(16):
			A11 = cipher_text[10] ^ key11
			A11 = S_inv[A11]

			A11_ = faulty_cipher_text[10] ^ key11
			A11_ = S_inv[A11_]

			if delta1 == A11 ^ A11_:
				candidates[delta1][10].append(key11)

		if not candidates[delta1][10]:
			continue

		for key8 in range(16):
			A8 = cipher_text[7] ^ key8
			A8 = S_inv[A8]

			A8_ = faulty_cipher_text[7] ^ key8
			A8_ = S_inv[A8_]

			if 3 * delta1 == A8 ^ A8_: # <----------------------
				candidates[delta1][7].append(key8)

		if not candidates[delta1][7]:
			continue

"""


if __name__ == "__main__":
	aes = SmallScaleAES(rounds=10, rows=4, cols=4, wordSize=4)

	# ex_1(aes)

	ex_3(aes)
