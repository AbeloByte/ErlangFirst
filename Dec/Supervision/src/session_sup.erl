-module(session_sup).
-behaviour(supervisor).

-export([start_link/0, start_session/1, stop_session/1]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, session_sup}, ?MODULE, []).

start_session(Username) ->
    ChildSpec = #{
        id => Username,
        start => {session_worker, start_link, [Username]},
        restart => permanent,
        shutdown => 5000,
        type => worker,
        modules => [session_worker]
    },
    case supervisor:start_child(session_sup, ChildSpec) of
    {ok, Pid} ->
        % is used to register the user session like username => connected value
        session_registry:register_session(Username),
        {ok, Pid};

    Error ->
        Error
    end.

stop_session(Username) ->
    case supervisor:terminate_child(session_sup, Username) of
        ok ->
            % this is to delete or remove the terminated child specification because it get terminated
            supervisor:delete_child(session_sup, Username),
            % once it's session stoped we also need to remove its session from the session registry
            session_registry:unregister_session(Username),
            ok;
        Error ->
            Error
    end.

init([]) ->
    {ok, {
        #{strategy => one_for_one,
          intensity => 5,
          period => 10},
        []
    }}.
