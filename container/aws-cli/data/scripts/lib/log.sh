#!/usr/bin/env bash

log_info() {
    echo "${@}"
    return $?
}

log_err()
{
    echo "${@}" 1>&2
    return $?
}
