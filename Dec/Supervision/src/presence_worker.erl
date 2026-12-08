
-module(presence_worker).
-behaviour(gen_server).

-export([start_link/0]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2,
         terminate/2, code_change/3]).

start_link() ->
    gen_server:start_link({local, presence_worker}, ?MODULE, [], []).

init([]) ->
    io:format("Presence worker started! PID: ~p~n", [self()]),
    {ok, #{users => []}}.

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Request, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(Reason, _State) ->
    io:format("Presence worker terminated: ~p~n", [Reason]),
    ok.

code_change(_OldVersion, State, _Extra) ->
    {ok, State}.
