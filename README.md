# 宝石效果全叠加（All Gems Stack）v1.0.2

适用游戏：**Abyssal Lapidary（地渊珠宝匠）**

## 这个模组改了什么

原版制作饰品时只把 **GemPower 最高的一颗真实宝石**（主石）的词条写进饰品的结算数组；佩戴时又只处理数组第一项。本模组放开这个限制：

1. 饰品中**所有真实宝石**都会进入结算列表，不再只保留一颗“主石”。
2. 佩戴时**整份结算列表都会生效**；每颗宝石的词条会按原版属性系统支持的叠加方式一起结算，本模组不重写百分比公式。

具体效果：

- 宝石的**正面词条、负面词条、特殊词条都会一起叠加**，不再只有主石生效。
- 每颗宝石原本的 `Add` / `Multiply` 类型和数值不变，最终合成公式仍由**游戏原生属性系统**计算；本模组没有另写百分比公式。
- **仿制宝石（设计图纸用的占位宝石）仍然不提供属性**，原版对“非真实宝石”的过滤保留。
- 没有修改宝石、饰品、数据表或存档的数值。

## 已知限制与副作用

- **旧存档里已经做好的饰品不会自动生效。** 旧饰品的结算列表在制作时已经固定为只有主石；请在珠宝台重新编辑该饰品一次（或重新制作）后，新结算规则才会写入。
- **“主石”的排序含义变了。** 原版列表第一项是 GemPower 最高的宝石；现在列表包含全部真实宝石并沿用 `AllGemDatas` 的顺序。原版中依赖列表首项的功能（例如结果界面的默认命名、制作参考预览）可能改用列表第一颗宝石，而不是最高的那颗。
- **界面文案未改。** 原版结果界面的词条卡片固定写“主石”；现在会为每颗生效宝石生成卡片，但这些卡片可能都显示原版的“主石”文字。这只是标签文案问题，按代码分析全部宝石都已参与结算。
- 游戏更新到其他版本后，两个被修改的蓝图字节码布局可能变化，届时不要强行安装。
- 如果其他模组也覆盖了 `BP_JewelryActor` 或 `BP_CharacterSubsystem` 这两个包，只能有一个生效。
- 模组只向 `Paks` 目录添加三个新文件，不覆盖或改写任何原始游戏文件；卸载时删除这三个文件即可。

## 安装

**方式一：双击 `install.bat`（推荐）**

1. 先把整个压缩包解压到一个普通文件夹（不要在压缩包预览窗口里直接双击）。
2. 先退出游戏。
3. 双击本目录的 `install.bat`。它会调用同目录的 `install.ps1`，自动查找 Steam 库中的游戏、检查版本并把三个模组文件复制到 `GCMC\Content\Paks\`。
4. 看到 `Installation finished.` 后按任意键关闭窗口，再启动游戏。

如果游戏安装在 `Program Files` 等受保护目录，右键 `install.bat` 选择“以管理员身份运行”。

**方式二：手动复制**

1. 先退出游戏。
2. 建议备份存档：`%LOCALAPPDATA%\GCMC\Saved\SaveGames`。
3. 把下面三个文件复制到游戏的  
   `<游戏安装目录>\GCMC\Content\Paks\`  
   例如：`E:\SteamLibrary\steamapps\common\Abyssal Lapidary\GCMC\Content\Paks\`
   - `GCMC-AllGemsStack_P.utoc`
   - `GCMC-AllGemsStack_P.ucas`
   - `GCMC-AllGemsStack_P.pak`
4. 正常启动游戏。

如果之前装过 v1.0.0 或 v1.0.1，用本版本的同名三个文件覆盖即可（运行新版 `install.bat` 也会覆盖）。

**方式三：直接运行 PowerShell 脚本**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会自动在 Steam 库中查找游戏。如果找不到，可以显式指定：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -GameDir "E:\SteamLibrary\steamapps\common\Abyssal Lapidary"
```

加 `-CheckOnly` 只检查版本和路径、不复制文件。若可执行文件的 SHA-256 与目标版本不一致，脚本默认拒绝安装；确认要继续时才加 `-Force`。

## 卸载

先退出游戏，然后**双击本目录的 `uninstall.bat`**，它会调用同目录的 `uninstall.ps1` 并删除 `GCMC\Content\Paks\` 下的三个模组文件。如果提示权限不足，右键 `uninstall.bat` 选择“以管理员身份运行”。

也可以手动删除 `GCMC\Content\Paks\` 下的这三个文件：

- `GCMC-AllGemsStack_P.utoc`
- `GCMC-AllGemsStack_P.ucas`
- `GCMC-AllGemsStack_P.pak`

或在 PowerShell 中运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

卸载不会恢复任何原始文件，因为这个模组从未覆盖过原始游戏文件。

## 静态验证摘要

已做（没有启动游戏）：

- `retoc verify`：模组容器校验通过。
- 新容器中两个被替换包的 chunk ID、包路径、StoreEntry 与基础容器中对应包一致，说明它是覆盖补丁而不是新增重复资源。
- 用 CUE4Parse 挂载“原始容器 + 模组容器”后重新加载并反编译两个蓝图：
  - `BP_JewelryActor.RebuildMainGem` 的 `JumpIfNot` 目标为 `560`，循环不再只留下最强的一颗。
  - `BP_CharacterSubsystem.ApplyAdornmentItemModifiers` 的比较调用变为 `GreaterEqual_IntInt(i, 0)`，佩戴分支不再只处理下标 `0`。
  - `bStackable = true` 保留，`bSelectMax` 的赋值来源变为 `bDestroyNextDay`（`DT_MineralModifiers` 的全部 90 条词条中该字段均为 `false`）。

未做（按你的选择）：未做进一步游戏内数值实测。详见 `TECHNICAL-NOTES.md`。

## 文件校验值

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `GCMC-AllGemsStack_P.utoc` | 692 | `F5A41D34E6A9731A4B6343E8DEBEB618DD7F08CFF9E9DFE906451FF864C5CC9A` |
| `GCMC-AllGemsStack_P.ucas` | 437572 | `3B636E9764666D387A5CE93CBBC295184EA1E1ECBA5727DA63FDA2C6FF75E6DD` |
| `GCMC-AllGemsStack_P.pak` | 347 | `75E7144577253917F6DA7312EF5E585B12FB728226A22B0938323751A6B555CD` |
