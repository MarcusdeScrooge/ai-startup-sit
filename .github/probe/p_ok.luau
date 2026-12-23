print("loadstring",pcall(function() return loadstring("return 41+1")() end))
print("source",pcall(function() local m=Instance.new("ModuleScript") m.Source="return 43" m.Parent=workspace return require(m) end))
print("enc",pcall(function() local E=game:GetService("EncodingService") local b=E:CompressBuffer(buffer.fromstring(string.rep("abc",1000)),Enum.CompressionAlgorithm.Zstd,9) return buffer.len(b) end))
