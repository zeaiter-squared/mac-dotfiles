local dap = require('dap')
local dapview = require('dap-view')
local js_debug_path = os.getenv("HOME") .. "/.local/share/nvim/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"
local go_debug_path = os.getenv("HOME") .. "/.local/share/nvim/mason/packages/delve/dlv"
local py_debug_path = os.getenv("HOME") .. "/.local/share/nvim/mason/packages/debugpy/venv/bin/python"

dapview.setup({
    winbar = {
        show = true,
        controls = {
            enabled = true,
        },
    },
    windows = {
        position = "right",
        size = 0.5,
        terminal = {
            size = 0.35,
            position = "below",
        }
    }
})
require('dap-python').setup(py_debug_path)
require('dap-go').setup({
    delve = {
        path = go_debug_path,
    },
})

dap.adapters["pwa-node"] = {
    type = "server",
    host = "localhost",
    port = "${port}",
    executable = {
        command = "node",
        args = {
            js_debug_path, "${port}"
        },
    },
}

dap.adapters["pwa-chrome"] = {
    type = "executable",
    command = "node",
    port = "${port}",
    executable = {
        command = "node",
        args = {
            js_debug_path, "${port}"
        },
    },
}

local languages = {
    "javascript",
    "typescript",
    "javascriptreact",
    "typescriptreact",
}

for _, language in ipairs(languages) do
    dap.configurations[language] = {
        {
            name = "Launch file",
            type = "pwa-node",
            request = "launch",
            program = "${file}",
            cwd = "${workspaceFolder}",
            runtimeExecutable = "node",
        },
        {
            name = "Debug payload ingestion",
            type = "pwa-node",
            request = "launch",
            cwd = "${workspaceFolder}",
            runtimeExecutable = "pnpm",
            runtimeArgs = {"payload", "run", "tools/ingestion/index.ts"},
            console = "integratedTerminal",
            internalConsoleOptions = "neverOpen",
            sourceMaps = true,
            skipFiles = {"<node_internals>/**", "node_modules/**"},
        },
        {
            name = "Debug payload upload to DEV",
            type = "pwa-node",
            request = "launch",
            cwd = "${workspaceFolder}",
            runtimeExecutable = "pnpm",
            runtimeArgs = {"payload", "run", "tools/upload/data.ts", "dev"},
            console = "integratedTerminal",
            internalConsoleOptions = "neverOpen",
            sourceMaps = true,
            skipFiles = {"<node_internals>/**", "node_modules/**"},
        },
        {
            name = "Next.js: debug server-side",
            type = "pwa-node",
            request = "launch",
            cwd = "${workspaceFolder}",
            runtimeExecutable = "pnpm",
            runtimeArgs = {"dev"},
            console = "integratedTerminal",
            protocol = "inspector",
            sourceMaps = true,
            skipFiles = {"<node_internals>/**", "node_modules/**"},
        },
        {
            name = "Next.js: attach to process",
            type = "pwa-node",
            request = "attach",
            cwd = "${workspaceFolder}",
            processId = nil,
            port = 9230,
            restart = true,
            sourceMaps = true,
            skipFiles = {"<node_internals>/**", "node_modules/**"},
        },
        {
            type = "pwa-chrome",
            request = "attach",
            name = "Next.js: debug client-side",
            cwd = "${workspaceFolder}",
            port = 9222,
            sourceMaps = true,
            protocol = "inspector",
            webRoot = "${workspaceFolder}",
            url = "http://localhost:3000",
            skipFiles = {"<node_internals>/**", "node_modules/**"},
        },
    }
end

vim.highlight['DapBreakpoint'] = {}
vim.highlight['DapBreakpointCondition'] = {}
vim.highlight['DapLogPoint'] = {}
vim.highlight['DapStopped'] = {}
vim.highlight['DapBreakpointRejected'] = {}

vim.fn.sign_define('DapBreakpoint', {text='', texthl='DapBreakpoint', linehl='', numhl=''})
vim.fn.sign_define('DapBreakpointCondition', {text='', texthl='DapBreakpointCondition', linehl='', numhl=''})
vim.fn.sign_define('DapLogPoint', {text='', texthl='DapLogPoint', linehl='', numhl=''})
vim.fn.sign_define('DapStopped', {text='', texthl='DapStopped', linehl='', numhl=''})
vim.fn.sign_define('DapBreakpointRejected', {text='', texthl='DapBreakpointRejected', linehl='', numhl=''})

vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint)
vim.keymap.set('n', '<leader>dB',
    function()
        local condition = vim.fn.input("Breakpoint condition (optional): ")
        local hit_condition = vim.fn.input("Hit count (optional): ")

        condition = condition ~= "" and condition or nil
        hit_condition = hit_condition ~= "" and hit_condition or nil
        dap.toggle_breakpoint(condition, hit_condition)
    end
)
vim.keymap.set('n', '<leader>dc', dap.continue)
vim.keymap.set('n', '<leader>dg', dap.run_to_cursor)
vim.keymap.set('n', '<leader>dr', dap.restart)
vim.keymap.set('n', '<leader>dq', dap.terminate)
vim.keymap.set('n', '<leader>dt', function() dapview.toggle(true) end)
vim.keymap.set('n', '<leader>dw', ':DapViewWatch<CR>')

vim.keymap.set('n', '<F2>', dap.step_out)
vim.keymap.set('n', '<F3>', dap.step_over)
vim.keymap.set('n', '<F4>', dap.step_back)
vim.keymap.set('n', '<F5>', dap.step_into)
