build:
	hexo clean
	hexo g

server: build
	hexo server

deploy: build
	hexo d

install:
	npm install -g hexo-cli
	npm install
	
push:
	git add .
	git commit
	git push