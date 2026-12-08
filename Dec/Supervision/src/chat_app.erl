
-module(chat_app).
-behaviour(application).

-export([start/2, stop/1]).

start(StartType, StartArgs) ->
    % types - normal , failover,takeover
    io:format("Startup type: ~p~n", [StartType]),
    io:format("Startup arguments: ~p~n", [StartArgs]),
    chat_sup:start_link().

stop(_State) ->
    ok.
