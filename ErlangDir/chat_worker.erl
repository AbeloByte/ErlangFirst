-module(chat_worker).

-export([start/0]).

start() ->
    loop().

loop() ->
    receive
        {From, Message} ->
            io:format(
                "Node ~p received: ~p~n",
                [node(), Message]
            ),

            From ! {response, Message},

            loop()
    end.
