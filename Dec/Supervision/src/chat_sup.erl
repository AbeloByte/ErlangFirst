-module(chat_sup).
-behaviour(supervisor).

-export([start_link/0]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, chat_sup}, ?MODULE, []).

init([]) ->
    ChatWorker = #{
        id => chat_worker,
        start => {chat_worker, start_link, []},
        restart => permanent,
        shutdown => 5000,
        type => worker,
        modules => [chat_worker]
    },

    PresenceWorker = #{
        id => presence_worker,
        start => {presence_worker, start_link, []},
        restart => transient,
        shutdown => 5000,
        type => worker,
        modules => [presence_worker]
    },

SessionSup = #{
        id => session_sup,
        start => {session_sup,start_link,[]},
        restart => permanent,
        shutdown => infinity,
        type => supervisor,
        modules => [session_sup]
},
SessionRegistry = #{
        id => session_registry,
        start => {session_registry,start_link,[]},
        restart => permanent,
        shutdown => 5000,
        type => worker,
        modules => [session_registry]
},


    {ok, {
        #{strategy => rest_for_one,
          intensity => 3,
          period => 5},
        [ChatWorker, PresenceWorker,SessionRegistry,SessionSup]
    }}.

% The supervisor allows up to 3 restarts within 5 seconds.
%  If the limit is exceeded, the supervisor itself terminates.
