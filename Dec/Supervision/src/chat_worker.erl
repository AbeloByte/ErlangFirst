
-module(chat_worker).
-behaviour(gen_server).

-export([start_link/0, send_message/2, get_message/0, send_message_sync/2]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2,
         terminate/2, code_change/3]).

start_link() ->
    gen_server:start_link({local, chat_worker}, ?MODULE, [], []).

init([]) ->
    io:format("Chat worker started! PID: ~p~n", [self()]),
    {ok, #{messages => []}}.

send_message(Sender,Text) ->
    gen_server:cast(chat_worker, {new_message,  Sender,Text}).

get_message() ->
    gen_server:call(chat_worker, {get_message}).

send_message_sync(Sender,Text) ->
    gen_server:call(chat_worker, {send_message, Sender,Text}).

handle_call({get_message}, _From, State) ->
    Messages = maps:get(messages, State),
    {reply, Messages, State};

handle_call({send_message, Sender, Text}, _From, State)
        when is_list(Sender), Sender =/= [],
             is_list(Text), Text =/= [] ->

        Message = #{
        sender => Sender,
        text => Text
},
        PreviousMessages = maps:get(messages, State),
        NewMessages = PreviousMessages ++ [Message],
        NewState = State#{messages => NewMessages},
        {reply, ok, NewState};

handle_call({send_message, _Sender, _Text}, _From, State) ->
    {reply, {error, invalid_message}, State};

handle_call(_Request, _From, State) ->
    {reply, {error, unknown_request}, State}.

handle_cast({new_message,  Sender,Text}, State) when is_list(Sender), Sender =/= [],
             is_list(Text), Text =/= [] ->

    Message = #{
    sender => Sender,
    text => Text    },

    PreviousMessages = maps:get(messages, State),
    NewMessages = PreviousMessages ++ [Message],
    NewState = State#{messages => NewMessages},
    {noreply, NewState};

handle_cast(_Request, State) ->
    {noreply, State}.

handle_info({new_message, Msg}, State) ->
    PreviousMessages = maps:get(messages, State),
    NewMessages = PreviousMessages ++ [Msg],
    NewState = State#{messages => NewMessages},
    io:format("New chat message: ~s~n", [Msg]),
    {noreply, NewState};

handle_info(Message, State) ->
    io:format("Unknown message: ~p~n", [Message]),
    {noreply, State}.

terminate(Reason, _State) ->
    io:format("Chat worker terminated: ~p~n", [Reason]),
    ok.

code_change(_OldVersion, State, _Extra) ->
    {ok, State}.
