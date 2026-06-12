# SVN 忽略操作指南（给 AI 用）

## 快速参考

### 设置全局忽略（递归作用于整个工作副本）

```
svn propset svn:global-ignores "pattern1
pattern2
pattern3" <项目根目录>
```

### 设置目录级忽略（仅作用于单个目录）

```
svn propset svn:ignore "pattern1
pattern2" <目标目录>
```

### 追加到已有忽略列表

```
svn propget svn:ignore <目录> > temp.txt
echo 新规则 >> temp.txt
svn propset svn:ignore -F temp.txt <目录>
```

### 删除某个忽略规则

```
svn propget svn:ignore <目录> | findstr /v "要删除的规则" > temp.txt
svn propset svn:ignore -F temp.txt <目录>
```

### 删除目录的所有忽略

```
svn propdel svn:ignore <目录>
```

### 查看当前忽略规则

```
svn propget svn:global-ignores <根目录>
svn propget svn:ignore -R <根目录>
```

### 查看实际被忽略的文件

```
svn status --no-ignore | findstr "^I"
```

---

## svn:global-ignores 与 svn:ignore 的区别

| | svn:ignore | svn:global-ignores |
|------|------|------|
| 作用范围 | 单个目录 | 整个工作副本（递归） |
| SVN 版本要求 | 1.0+ | 1.8+ |
| 适用场景 | 某目录特有的文件 | 全局适用的规则 |
| 例子 | `src/types` 忽略 `auto-imports.d.ts` | 所有目录忽略 `target` |

**判断原则**：如果所有目录都适用，用 `svn:global-ignores`。如果只针对某个目录，用 `svn:ignore`。

---

## 常见项目类型的忽略模板

### Maven / Java 项目
```
target
*.iml
.idea
.flattened-pom.xml
*.class
*.jar
*.log
```

### Node.js / 前端项目
```
node_modules
dist
.env.local
*.log
```

### IDEA 通用
```
.idea
*.iml
out
```

### 通用（系统垃圾文件）
```
Thumbs.db
.DS_Store
*.tmp
*.bak
```

---

## 给 AI 的编码警告

在 Windows 上创建与 SVN 交互的脚本（.ps1、.bat）时：

1. 被 bat 调用的 .ps1 文件**严禁出现任何中文字符**（注释、字符串、路径）
2. .ps1 文件必须用 **UTF8BOM** 编码（`Out-File -Encoding UTF8BOM`）
3. 文件名只能用 **ASCII** 字符
4. bat 文件必须在调用 PowerShell 前加 `chcp 65001 >nul`

原因：cmd.exe（GBK/CP936）与 PowerShell（UTF-8）之间的编码边界会静默损坏非 ASCII 字符，导致解析器报错、输出乱码、文件找不到，且无明确错误提示。

---

## 查询工具使用方式

1. 把 `svn-ignore-query.ps1` 和 `svn-ignore-query.bat` 放在 SVN 项目的父目录下
2. 双击 `svn-ignore-query.bat`
3. 结果输出到同目录下的 `svn-ignore-report.txt`

查询指定目录：

```powershell
.\svn-ignore-query.ps1 -Root "D:\某个路径\项目目录"
```
