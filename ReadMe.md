
## About

**Rune.rb** is a game server written in Ruby. It's written to serve targets using the RuneTek3 client with 317 or 377 cache.

## Setup 

You can use the below commands to clone the game server repository and install it's dependencies.
```shell
$ git clone https://sickday.sh/rrb/game-server.git
$ cd game-server
$ bundle install
```

## Usage
You'll need an appropriate 317 or 377 client to connect to the server application.** You can launch an instance of the application using `rake`:
```shell
$ bundler exec rake rune:start 
```

<sub><sub>**During my tests, I used [refactored-client](https://github.com/Jameskmonger/317refactor) or [refactored-317](https://gitlab.com/jscranton55/refactored-317) for all 317 testing. I exclusively used [refactored-client-377](https://github.com/Promises/refactored-client-377) for any and all 377 testing.</sub></sub>
