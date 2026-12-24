#!/usr/bin/env bash
# shellcheck shell=bash
# Development image: only errors are streamed to the container output
export ENTRYPOINT_STREAM_LOGS="${ENTRYPOINT_STREAM_LOGS:-errors}"

# Go toolchain image — pre-set service-discovery vars to skip __find_* subprocess forks
# entrypoint.sh sources this before the ${VAR:-$(function)} expansions, so each
# non-empty assignment here silently short-circuits the matching find call.
export PHP_INI_DIR="${PHP_INI_DIR:-none}"
export PHP_BIN_DIR="${PHP_BIN_DIR:-none}"
export HTTPD_CONFIG_FILE="${HTTPD_CONFIG_FILE:-none}"
export NGINX_CONFIG_FILE="${NGINX_CONFIG_FILE:-none}"
export MYSQL_CONFIG_FILE="${MYSQL_CONFIG_FILE:-none}"
export PGSQL_CONFIG_FILE="${PGSQL_CONFIG_FILE:-none}"
export MONGODB_CONFIG_FILE="${MONGODB_CONFIG_FILE:-none}"

# This image has no long-running daemon; suppress the startup banner and health loop
export ENTRYPOINT_MESSAGE="${ENTRYPOINT_MESSAGE:-no}"
export HEALTH_ENABLED="${HEALTH_ENABLED:-no}"
# Tell __start_init_scripts this is a config-only init — no daemon process or PID file expected
export SERVICE_USES_PID="${SERVICE_USES_PID:-no}"
