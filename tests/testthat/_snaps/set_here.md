# set_here() messages for the working directory

    Code
      set_here()
    Message
      Created file .here in <directory> . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.
    Code
      set_here()
    Message
      File .here already exists in <directory> . To use it, start a new R session in that directory, or call `here::i_am(".here")` in this session.

# set_here() messages for another directory

    Code
      set_here(other)
    Message
      Created file .here in <directory> . To use it, start a new R session in that directory, or call `setwd("<directory>")` and then `here::i_am(".here")` in this session.
    Code
      set_here(other)
    Message
      File .here already exists in <directory> . To use it, start a new R session in that directory, or call `setwd("<directory>")` and then `here::i_am(".here")` in this session.

# set_here() messages for the project root of this session

    Code
      set_here()
    Message
      Created file .here in <directory> . This directory is already the project root of this session.
    Code
      set_here()
    Message
      File .here already exists in <directory> . This directory is already the project root of this session.

# set_here() message for a .here directory

    Code
      set_here()
    Condition
      Error:
      ! .here in <directory> is a directory, not a file.
      Remove or rename it, and try again.

# set_here() prints nothing with `verbose = FALSE`

    Code
      set_here(verbose = FALSE)
      set_here(verbose = FALSE)

# set_here() messages for an invalid path

    Code
      set_here("no-such-directory")
    Condition
      Error:
      ! `path` is not an existing directory: "no-such-directory"

---

    Code
      set_here(NA_character_)
    Condition
      Error:
      ! `path` must be a character vector of length one and not `NA`.

