-module(chat_server).

-export([start/0, loop/0]).

start() ->
    register(chat_server, self()),
    io:format("Chat server started on ~p~n", [node()]),
    loop().

loop() ->
    receive
        {From, Message} ->
            io:format("Received: ~p~n", [Message]),
            From ! {chat_reply, Message},
            loop()
    end.
