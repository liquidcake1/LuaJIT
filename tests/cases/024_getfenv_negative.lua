-- commit: 9d777346
-- category: same
-- reason: Negative levels give an error in both versions.
print(pcall(getfenv, -1))
print(pcall(setfenv, -1, {}))
