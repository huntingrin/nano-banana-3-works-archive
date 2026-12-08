# 超过 100MB 的原视频：分段存放

GitHub 不允许单个文件超过 100MB。下面 3 个原视频超过了这个限制，所以按字节切成 2 段，放在本目录。
每个分段都小于 100MB，作为普通 git 文件提交（没有用 Git LFS，也没有用 Release）。
分段文件名是该分段自身字节的 sha256。把两段按顺序首尾拼接，就能还原出和原视频逐字节一致的文件，
还原后的 sha256 与原视频文件名一致。

## 还原方法

在仓库根目录运行：

```bash
# nano-banana-parallax 技能：一发生成滚动视差网站（@genevieve__h）
cat media/parts/cd76341e9b51dc1d154633906fb84aeaa88776345cba7b9508e7a25ad344adea.bin \
    media/parts/76ada7f9eceb937bb21d460a8ad6849ead4c4eba7ab5bbe40111f849e3180b93.bin \
    > 99f259395b258443c96f2d52d88afb2d2533ae21df0e03ec22704933e7198a52.mp4

# 法语评测：编辑精度与一致性（@juliencdt）
cat media/parts/7dbf2764f545af587981d41c2d2600aa447ef6ad142dc406869518a5221f3109.bin \
    media/parts/7973005e171721b5076d7756f2032e3dbb91732eff5cdbe60581856a96d87cff.bin \
    > f588f8ef20dace02b9e3641320170e2bb69f9f658ef91b409868c5a57f4ccb3a.mp4

# 「她不怕霸凌者」短片（@Ankit_patel211）
cat media/parts/66edbbcff95b0185dcb6f89b0b9526235f2a2996efc005f2efd4defa4541ebf9.bin \
    media/parts/5126b895b84a18fce8e9a0a484112f5fe523ef7898c62f3969a8efd1a8f52c59.bin \
    > 79f9a88aad6a4a884bb08f2207348ac38a65a6d90779f91adffebd2d7a64d7b7.mp4
```

还原后可以用 `shasum -a 256 <文件名>` 核对，结果应等于文件名。

| 作品（原帖） | 原视频 sha256 / 大小 | 分段1 | 分段2 |
| --- | --- | --- | --- |
| [nano-banana-parallax 技能](https://x.com/genevieve__h/status/2130348417347948565) | `99f25939…` 109,675,161 字节 | `cd76341e…bin` 94,371,840 字节 | `76ada7f9…bin` 15,303,321 字节 |
| [法语评测](https://x.com/juliencdt/status/2130408440593875410) | `f588f8ef…` 129,671,770 字节 | `7dbf2764…bin` 94,371,840 字节 | `7973005e…bin` 35,299,930 字节 |
| [「她不怕霸凌者」短片](https://x.com/Ankit_patel211/status/2130433088601850150) | `79f9a88a…` 118,675,135 字节 | `66edbbcf…bin` 94,371,840 字节 | `5126b895…bin` 24,303,295 字节 |
