# itsluo.github.io

这是一个基于 [Hexo](https://hexo.io/) 搭建的个人博客项目，使用 Landscape 主题，并通过 GitHub Pages 发布。

## 在线访问

博客地址：<https://itsluo.github.io/>

## 本地运行

请先安装 Node.js 和 npm，然后在项目目录执行：

```bash
npm install
npm run server
```

浏览器访问 <http://localhost:4000/> 即可预览。

## 常用命令

```bash
npm run clean    # 清理生成文件
npm run build    # 生成静态文件
npm run server   # 启动本地预览
npm run deploy   # 生成并部署到 GitHub Pages
```

也可以直接执行：

```bash
npx hexo clean
npx hexo generate
npx hexo deploy
```

## 发布配置

Hexo 配置位于 `_config.yml`。当前部署目标为：

- 仓库：`https://github.com/itsluo/itsluo.github.io.git`
- 网页分支：`gh-pages`

执行部署前，请确认已安装部署插件：

```bash
npm install
```

使用 HTTPS 推送时，GitHub 可能要求使用 Personal Access Token。也可以改用 SSH 地址并配置 SSH Key。

## 分支说明

- `source` 保存 Hexo 源码、文章和配置
- `gh-pages` 保存 Hexo 生成后的静态网站文件

修改文章后，在 `source` 分支执行生成和部署命令即可更新网站。

## 新建文章

```bash
npx hexo new post "文章标题"
```

文章会生成在 `source/_posts/` 目录下。

