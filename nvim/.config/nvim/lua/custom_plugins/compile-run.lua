-- split with given size, if not given, then decrease the height by 5
local split = function(size)
    vim.cmd("sp")

    local height = vim.api.nvim_win_get_height(0)

    if size == nil then
        size = -5
    end

    if size < 0 then
        height = height + size
    else
        height = size
    end

    vim.api.nvim_win_set_height(0, math.max(1, height))
end

vim.api.nvim_create_user_command("CompileAndRun", function(opts)
    vim.cmd("w") -- save current file first
    local size = tonumber(opts.args) or nil
    local fileType = vim.bo.filetype
    if fileType == "c" then
        split(size)
        vim.cmd("term gcc % -o %< && ./%< && rm %<")
    elseif fileType == "cpp" then
        split(size)
        vim.cmd("term g++ -std=c++23 -Wall % -o %< && ./%< && rm %<")
    elseif fileType == "python" then
        split(size)
        vim.cmd("term python3 %")
    elseif fileType == "markdown" then
        vim.cmd("MarkdownPreview")
    elseif fileType == "rust" then
        split(size)
        vim.cmd("term cargo run -q")
    elseif fileType == "haskell" then
        split(size)
        vim.cmd("term runghc %")
    elseif fileType == "typst" then
        vim.cmd("TypstPreview")
    -- toggle auto-compile in latex
    elseif fileType == "tex" then
        vim.cmd("VimtexCompile")
    end
end, {
    desc = "Compile and run",
    nargs = "?",
})

vim.api.nvim_create_user_command("CompileToDebug", function(opts)
    vim.cmd("w") -- save current file first
    local size = tonumber(opts.args) or nil
    local fileType = vim.bo.filetype
    if fileType == "c" then
        split(size)
        vim.cmd("term gcc -g % -o %<")
    elseif fileType == "cpp" then
        split(size)
        vim.cmd("term g++ -g % -o %<")
    elseif fileType == "typst" then
        split(size)
        vim.cmd("term typst compile %")
    elseif fileType == "haskell" then
        local filePath = vim.fn.expand("%:p")
        split(size)
        vim.cmd("term ghci")
        vim.defer_fn(function()
            vim.api.nvim_chan_send(
                vim.b.terminal_job_id,
                ":load " .. vim.fn.fnameescape(filePath) .. "\n"
            )
        end, 300)
    end
end, {
    desc = "Compile current file to debug",
    nargs = "?",
})
