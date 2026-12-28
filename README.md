# 宝石效果全叠加（All Gems Stack）v1.1.6

适用游戏：**Abyssal Lapidary（地渊珠宝匠）**

- Steam AppID：`3797790`
- 目标版本：`1.0.8c`，Steam 构建 `27716229`
- 引擎：Unreal Engine `5.7.4`（`++UE5+Release-5.7-CL-51494982`），Shipping + IoStore 容器

## 这个模组改了什么

原版制作饰品时只把 **GemPower 最高的一颗真实宝石**（主石）的词条写进饰品的结算数组；佩戴时又只处理数组第一项。本模组放开这个限制：

1. 饰品中**所有真实宝石**都会进入结算列表，不再只保留一颗“主石”。
2. 佩戴时**整份结算列表都会生效**；每颗宝石的词条会按原版属性系统支持的叠加方式一起结算，本模组不重写百分比公式。

具体效果：

- 宝石的**正面词条、负面词条、特殊词条都会一起叠加**，不再只有主石生效。
- 每颗宝石原本的 `Add` / `Multiply` 类型和数值不变，最终合成公式仍由**游戏原生属性系统**计算；本模组没有另写百分比公式。
- **仿制宝石（设计图纸用的占位宝石）仍然不提供属性**，原版对“非真实宝石”的过滤保留。
- 没有修改宝石、饰品、数据表或存档的数值。

### v1.1.6 修复：适配游戏 1.0.8c 更新

游戏 1.0.8c 更新后，旧版 v1.1.5 的模组容器在新版本游戏里启动时会报错（异步加载线程的 EXCEPTION_ACCESS_VIOLATION）。原因是新版游戏重新编译了 `BP_CharacterSubsystem` 等目标包，导入表从 517 条增至 547 条，旧版补丁资源里引用的导入索引和新版本体对不上。

v1.1.6 用 1.0.8c 的新原本体资产重新提取并重打了 5 个目标包的全部补丁：

- `BP_JewelryActor.RebuildMainGem`：主石过滤的跳转目标 688 → 560（保留全部非仿制宝石）
- `BP_CharacterSubsystem.ApplyAdornmentItemModifiers`：`i == 0` 判断的 `EqualEqual_IntInt` 改为 `GreaterEqual_IntInt`；`bSelectMax` 来源字段改为 `bDestroyNextDay`
- `BPPDA_Item_Jewelry.UpdateDefaultsOnLoad`：读档时保留已保存的 `ItemData.Modifiers`
- `WBP_JewelryMaking` / `WBP_JewelryResult`：词条列表的固定高度 240 滚动区域、常驻 20px 滚动条、`SetVisibility` 常量 3 → 4

功能与 v1.1.5 一致，仅重新适配 1.0.8c 的新导入表。

### v1.1.5 修复：全部宝石词条现在能随存档读回（已游戏内确认）

在 v1.1.4 及以前，制作完成时多颗宝石的词条虽然已写入存档，但游戏加载存档时，`BPPDA_Item_Jewelry.UpdateDefaultsOnLoad` 会把已保存的 `FSItemData.Modifiers` 数组覆盖成 `FunctionalGemDatas[0].Modifiers`。因此读档后只剩下第一颗宝石的一条词条，看起来像效果没有保存；重新制作一次才会再次生效。

v1.1.5 修改了这处读档逻辑：`UpdateDefaultsOnLoad` 现在保留已保存的 `ItemData.Modifiers`，不再用第 0 颗宝石覆盖。重新制作并保存一次后的饰品，读档后仍应保持全部宝石词条。

### v1.1.4 更新公告

饰品制作完成界面对宝石效果进行了 UI 更新，现在可以通过拖动滚动条查看多颗宝石效果。

**bug修复：**
修复了饰品制作完成界面镶嵌过多宝石时，宝石信息 UI 将“完成打造”按钮挤出屏幕的 bug。

- 词条列表固定在高度 240 的滚动区域中，滚动条常驻显示、宽 20 像素，可用鼠标左键按住拖动；
- 同时把运行时 `VerticalBox_JewelryModifier->SetVisibility` 的可见性从 `HitTestInvisible` 改为 `SelfHitTestInvisible`，确保拖动输入能到达滚动条；
- 下方“完成打造”“摄影模式”“保存方案”按钮恢复固定位置。

### v1.1.2 / v1.1.3 新增：制作台列表可拖动滚动条

多宝石饰品在制作台右侧会为每颗宝石生成一张词条卡片。卡片变多后，原版界面会把下方滑条和“完成打造”按钮顶出屏幕。v1.1.1 给制作台列表 `WBP_JewelryMaking` 加了**固定高度 240 的滚动区域**；v1.1.2 把滚动条设为常驻显示并加宽。v1.1.3 修正了运行时把整个词条窗口设为 `HitTestInvisible` 的问题——原版 `UpdateMetric` 每次填表都会把它设成该值，导致子控件可见但收不到鼠标输入。现在改为 `SelfHitTestInvisible`，面板自身仍不拦截，但滚动条可接收鼠标拖动。

- 滚动条 `ScrollBarVisibility = Visible`、`AlwaysShowScrollbar = true`、`AlwaysShowScrollbarTrack = true`，宽度 `ScrollbarThickness = 20`；
- 列表仍然显示全部宝石卡片，可以用鼠标左键拖动滚动条查看；不依赖鼠标滚轮（制作台原有的滚轮/镜头绑定没有改动）；
- 下方滑条、制作时间和“完成打造”按钮不再随卡片数量下移；
- 只改了界面容器，`FunctionalGemDatas` 和结算逻辑没有变化，宝石效果仍然全部生效。

> 修复了饰品制作界面镶嵌过多宝石时，宝石信息UI将“完成打造”按钮挤出屏幕的bug

## 已知限制与副作用

- **旧版存档里已经只保存了主石一条词条的饰品不会自动补全。** 如果旧存档的数据本身只有一条词条，请在珠宝台重新编辑该饰品一次（或重新制作）并保存；v1.1.5 之后读档会保留这份全部宝石词条。
- **“主石”的排序含义变了。** 原版列表第一项是 GemPower 最高的宝石；现在列表包含全部真实宝石并沿用 `AllGemDatas` 的顺序。原版中依赖列表首项的功能（例如结果界面的默认命名、制作参考预览）可能改用列表第一颗宝石，而不是最高的那颗。
- **界面文案未改。** 原版结果界面的词条卡片固定写“主石”；现在会为每颗生效宝石生成卡片，但这些卡片可能都显示原版的“主石”文字。这只是标签文案问题，按代码分析全部宝石都已参与结算。
- **佩戴饰品界面仍可能只显示第一项效果。** “佩戴饰品”详情卡的效果区只显示一条词条（例如 `经验获取速度 +18%`），但存档里的饰品词条数组已经包含全部宝石；所有词条仍会正常生效。这是单独的详情 UI 显示限制，本版未修改。
- 游戏更新到其他版本后，被修改的蓝图资源可能失效，届时不要强行安装。
- 如果其他模组也覆盖了 `BP_JewelryActor`、`BP_CharacterSubsystem` 或 `WBP_JewelryMaking` 这些包，只能有一个生效。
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

如果之前装过 v1.0.0、v1.0.1 或 v1.0.2，用本版本的同名三个文件覆盖即可（运行新版 `install.bat` 也会覆盖）。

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

## 验证状态

- v1.0.1 / v1.0.2：已在本机成功加载；只读检查最新存档时，两颗红宝石的两条 `FacetedGemSell` 词条都在已生效的属性修饰器列表中。
- v1.1.3：`retoc verify` 通过；用 CUE4Parse 从新容器重新加载了三个被替换包，`WBP_JewelryMaking` 的新控件链为
  `Overlay_1 → OverlaySlot_0 → ScrollBox（包在已设为高度 240 的 SizeBox_JewelryModifiers 内）→ ScrollBoxSlot → VerticalBox_JewelryModifiers → 词条卡片`，
  并能识别 `ScrollBox` / `ScrollBoxSlot` 类型；同时读回 `AlwaysShowScrollbar=true`、`AlwaysShowScrollbarTrack=true`、`ScrollBarVisibility=Visible`、`ScrollbarThickness=20`。反编译 `UpdateMetric` 确认 `SizeBox_JewelryModifiers->SetVisibility` 的常量已从 `3 (HitTestInvisible)` 变为 `4 (SelfHitTestInvisible)`。
- **游戏内确认（v1.1.3）：** 制作台词条区成功限制在固定高度内，鼠标左键可按住加宽后的滚动条拖动，查看其余宝石卡片；`完成打造` 按钮不再随宝石数量下移。
- v1.1.4：`retoc verify` 通过；用 CUE4Parse 从新容器重新加载了四个被替换包，`WBP_JewelryResult` 的新控件链为
  `VerticalBox_0 → VerticalBoxSlot_7 → SizeBox_JewelryModifierScroll（高度 240）→ SizeBoxSlot → ScrollBox_JewelryModifier → ScrollBoxSlot → VerticalBox_JewelryModifier`，
  并能识别 `ScrollBox` / `ScrollBoxSlot` 类型；同时读回相同的滚动条常驻显示与 20 像素宽度属性。反编译确认 `VerticalBox_JewelryModifier->SetVisibility` 的条件分支常量已从 `3 (HitTestInvisible)` 变为 `4 (SelfHitTestInvisible)`。
- **游戏内确认（v1.1.4）：** 制作完成确认界面词条列表固定在高度 240 的滚动区域内，鼠标左键可按住滚动条拖动查看全部卡片；“完成打造”“摄影模式”“保存方案”按钮不再被挤出屏幕。
- v1.1.5：`retoc verify` 通过；用 CUE4Parse 从新容器重新加载了五个被替换包（含 `BPPDA_Item_Jewelry`），并反编译确认 `UpdateDefaultsOnLoad` 中 `K2Node_MakeStruct_SItemData.Modifiers` 的赋值来源已从 `FunctionalGemDatas[0].Modifiers` 改为 `ItemData.Modifiers`，不再覆盖存档读回的多条词条。
- **游戏内确认（v1.1.5）：** 读取已经保存全部词条的存档后，多颗宝石的效果仍然生效，不需要重新制作。
- **游戏内确认（v1.1.6）：** 在更新后的 1.0.8c 游戏中，安装 v1.1.6 容器后能正常进入游戏，不再报错。

- v1.1.6（面向 1.0.8c）：`retoc verify` 通过；用 CUE4Parse 从更新后的游戏 Paks + 新模组容器重新加载了五个被替换包，均为 `FullyLoaded=True CanDeserialize=True`；反编译确认 `RebuildMainGem` 跳转目标为 560、`ApplyAdornmentItemModifiers` 使用 `GreaterEqual_IntInt` 与 `bDestroyNextDay`、`UpdateDefaultsOnLoad` 保留 `ItemData.Modifiers`，两个 WBP 的新滚动条 `SetVisibility` 常量已为 4。

## 文件校验值

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `GCMC-AllGemsStack_P.utoc` | 1139 | `4C8410A2B73FC98F2D03347C90063A29BA6AB0D183115EECFCDFB39C9DEFC445` |
| `GCMC-AllGemsStack_P.ucas` | 743647 | `2C476F67E93DC71B6118E1201C257D887B7A04F6B31B199C4FE9ED25CB6898DB` |
| `GCMC-AllGemsStack_P.pak` | 347 | `75E7144577253917F6DA7312EF5E585B12FB728226A22B0938323751A6B555CD` |
