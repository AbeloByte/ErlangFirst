
-module(user_manager).
-export([start/0, init/0]).

%% Start the manager process
start() ->
    spawn(?MODULE, init, []).

%% Initialize the manager with an empty map
init() ->
    loop(#{}).

%% Main manager loop
loop(Users) ->
    receive

        %% Start a new user
        {start_user, Username} ->
            {Pid, Ref} = user_process:start_user(Username),

            NewUsers = Users#{
                Username => #{
                    pid => Pid,
                    monitor => Ref
                }
            },

            io:format("Starting ~s with PID ~p~n", [Username, Pid]),

            loop(NewUsers);

        %% Return all registered users
        {get_users, From} ->
            From ! Users,
            loop(Users);

        %% Handle a crashed user
        {'DOWN', Ref, process, Pid, Reason} ->

            UserList = maps:to_list(Users),

            %% Find the user whose PID and monitor reference match
            DiedUser = lists:filter(
                fun({_Username, UserInfo}) ->
                    maps:get(pid, UserInfo) =:= Pid andalso
                    maps:get(monitor, UserInfo) =:= Ref
                end,
                UserList
            ),

            case DiedUser of

                [{Username, _UserInfo}] ->

                    io:format(
                        "~s crashed. Reason: ~p~n",
                        [Username, Reason]
                    ),

                    %% Create a replacement process
                    {NewPid, NewRef} =
                        user_process:start_user(Username),

                    %% Update the manager's state
                    NewUsers = Users#{
                        Username => #{
                            pid => NewPid,
                            monitor => NewRef
                        }
                    },

                    io:format(
                        "Restarted ~s with new PID ~p~n",
                        [Username, NewPid]
                    ),

                    loop(NewUsers);

                %% No matching user found
                [] ->
                    loop(Users)
            end

    end.
