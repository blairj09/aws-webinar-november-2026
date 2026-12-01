# Ask AWS Context about the Aurora Lending data.
#
# AWS Context keeps a context graph of the aurora_lending tables, with the
# business definitions from the data dictionary. This helper calls its MCP
# endpoint over HTTPS, signed with your AWS credentials. In Positron on Amazon
# SageMaker, those come from the Space's execution role, so there are no keys
# to set. The role needs read access to the agent context.

context_region <- function() Sys.getenv("POSIT_DEMO_CONTEXT_REGION", "us-east-1")
context_id <- function() Sys.getenv("POSIT_DEMO_CONTEXT_ID", "ac-1e6ce5dece2c4d74961a8ac5e31cf26c")

context_call <- function(tool, arguments) {
  creds <- paws.common::locate_credentials()
  body <- list(
    jsonrpc = "2.0",
    id = 1L,
    method = "tools/call",
    params = list(name = paste0("context___", tool), arguments = arguments)
  )
  resp <- httr2::request(sprintf("https://context-mcp.%s.api.aws/mcp", context_region())) |>
    httr2::req_headers(
      Accept = "application/json, text/event-stream",
      `MCP-Protocol-Version` = "2025-03-26"
    ) |>
    httr2::req_body_json(body, auto_unbox = TRUE) |>
    httr2::req_auth_aws_v4(
      aws_access_key_id = creds$access_key_id,
      aws_secret_access_key = creds$secret_access_key,
      aws_session_token = if (nzchar(creds$session_token)) creds$session_token,
      aws_service = "context-mcp",
      aws_region = context_region()
    ) |>
    httr2::req_timeout(120) |>
    httr2::req_error(is_error = function(resp) FALSE) |>
    httr2::req_perform()

  out <- httr2::resp_body_json(resp, simplifyVector = FALSE)
  if (!is.null(out$error)) {
    stop("AWS Context: ", out$error$message, call. = FALSE)
  }
  text <- vapply(out$result$content, function(x) x$text %||% "", character(1))
  if (isTRUE(out$result$isError)) {
    stop("AWS Context: ", paste(text, collapse = "\n"), call. = FALSE)
  }
  jsonlite::fromJSON(paste(text, collapse = ""), simplifyVector = FALSE)
}

#' Ask AWS Context a business question about the data. Prints the answer and
#' how many sources it cites, and returns the full response invisibly.
context_ask <- function(question) {
  res <- context_call("AgenticRetrieve", list(
    agentContextId = context_id(),
    messages = list(list(role = "USER", content = question))
  ))
  cat(res$answer, "\n\n")
  cat(sprintf("(%d sources cited by AWS Context)\n", length(res$citations)))
  invisible(res)
}

`%||%` <- function(x, y) if (is.null(x)) y else x
