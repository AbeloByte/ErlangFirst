
-module(session_worker).
-behaviour(gen_server).

-export([start_link/1,get_username/1]).
-export([init/1, handle_call/3, handle_cast/2,
         handle_info/2, terminate/2, code_change/3]).

start_link(Username) ->
    gen_server:start_link(?MODULE, Username, []).

init(Username) ->
    io:format("Session started for ~s~n", [Username]),
    {ok, #{username => Username}}.

get_username(Pid) ->
    gen_server:call(Pid, get_username).

handle_call(get_username, _From, State) ->
    {reply, maps:get(username, State), State};

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Message, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(Reason, _State) ->
    io:format("Session terminated: ~p~n", [Reason]),
    ok.

code_change(_OldVersion, State, _Extra) ->
    {ok, State}.
