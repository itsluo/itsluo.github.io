install:
	npm install -g hexo-cli
	npm install

build:
	hexo clean
	hexo g

server: build
	hexo server

deploy: build
	hexo d

push:
	git add .
	git commit
	git push



.pHONY: build server deploy install push