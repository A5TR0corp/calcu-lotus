@tool
extends Node

@warning_ignore_start("unused_signal")

signal money_changed
signal on_coin_inspected(coin: Coin)
signal coin_value_added(value: Array)
signal save
signal load
signal unlocks

@warning_ignore_restore("unused_signal")
