-module(session_registry).
-behaviour(gen_server).

-export([start_link/0,register_session/1,get_sessions/0,unregister_session/1]).
% -export([init/1]).
-export([init/1, handle_call/3, handle_cast/2,
         handle_info/2, terminate/2, code_change/3]).

start_link() ->
    gen_server:start_link({local, session_registry}, ?MODULE, [], []).

init([]) ->
    {ok, #{}}.


register_session(Username) ->
    gen_server:call(session_registry, {register, Username}).

get_sessions() ->
    gen_server:call(session_registry, get_sessions).

unregister_session(Username) ->
    gen_server:call(session_registry,{unregister_session,Username}).

handle_call({register,Username}, _From, State) ->
    NewState = State#{
    Username => connected
},
    {reply,ok,NewState};

handle_call(get_sessions, _From, State) ->
    {reply,State,State};

handle_call({unregister_session,Username},_From, State) ->
    NewState = maps:remove(Username,State),
    {reply,ok,NewState};

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Message, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVersion, State, _Extra) ->
    {ok, State}.
