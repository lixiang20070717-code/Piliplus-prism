# prism_ui（本地适配副本）

来源：FlClash v0.9.6 官方源码 `plugins/prism_ui`（上游固定提交 be311026e8951345a39a9152559aa924fd9dc021，GPL-3.0）。

PiliPlus 2.2.1 锁定 Flutter 3.47.9，而上游 prism_ui 使用了 Flutter 3.50 新增的
`ScrollCacheExtent` API。本副本只做了一处兼容降级：

- `lib/prism_list.dart`、`lib/route_motion_hold.dart`：
  `ScrollCacheExtent?` → `double?`，`ScrollCacheExtent.pixels(n)` → `n`，
  `scrollCacheExtent:` → `cacheExtent:`。

其余组件、token、动效与上游一致。原目录 `~/XiaomiMiMoProjects/flclash-official/plugins/prism_ui` 未被修改。
