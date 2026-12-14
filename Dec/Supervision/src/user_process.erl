-module(user_process).
-export([start_user/1,user_loop/1,send_to_user/3,register_user/2,unregister_user/2,load_users/1]).

%
user_loop(Username) ->
    receive
        Message ->
            io:format("~s received: ~p~n", [Username, Message]),
            user_loop(Username)
    end.

send_to_user(Username, Message, Users) ->
    case maps:find(Username, Users) of
        {ok, Pid} ->
            Pid ! Message,
            ok;
        error ->
            {error, user_not_found}
    end.

register_user(Username, Users) ->
    case maps:find(Username,Users) of
       {ok, _Pid} ->
            {error, user_already_exists};
        error ->
            Pid = spawn(?MODULE, user_loop, [Username]),
            NewUsers = Users#{Username => Pid},
            dets:insert(users_db, {Username, #{username => Username}}),
            {ok, NewUsers}
    end.

unregister_user(Username, Users) ->
     case maps:find(Username,Users) of
       {ok, Pid} ->
            exit(Pid,shutdown),
            NewUsers = maps:remove(username,Users),
            {ok,NewUsers};
        error ->
            {error,user_not_found}
    end.

load_users(ExistingUsers) ->
    SavedUsers = dets:match_object(users_db, {'_', '_'}),

    Users = lists:foldl(
        fun({Username, _Data}, Acc) ->
            case maps:find(Username, Acc) of
                {ok, Pid} ->
                    case is_process_alive(Pid) of
                    true ->
                        Acc;
                    false ->
                        NewPid = spawn(?MODULE, user_loop, [Username]),
                        Acc#{Username => NewPid}
                    end;
                error ->
                    NewPid = spawn(?MODULE, user_loop, [Username]),
                    Acc#{Username => NewPid}
            end
        end,
        ExistingUsers,
        SavedUsers
    ),

    {ok, Users}.


start_user(Username) ->
    % SavedUsers = dets:match_object(users_db, {'_', '_'}),
    Pid = spawn(?MODULE, user_loop, [Username]),
    Ref = erlang:monitor(process,Pid),
    receive
        {Down,Ref,process,Pid,Reason} ->
            io:format("The Running process with Pid ~p is Down with reason of ~p~n",[Pid,Reason]),

    {Pid,Ref}
    end.
