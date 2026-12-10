-module(user_process).
-export([user_loop/1,send_to_user/3,register_user/2]).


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
            {ok, NewUsers}
    end.
