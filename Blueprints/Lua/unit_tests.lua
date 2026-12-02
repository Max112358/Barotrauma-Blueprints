if SERVER then return end

local function clean_string_for_comparison(string_to_clean)
    string_to_clean = string_to_clean:gsub(' ', '')
    string_to_clean = string_to_clean:gsub('LinkToChat="false"', '')
    string_to_clean = string_to_clean:gsub('LinkToChat="true"', '')
    return string_to_clean
end

function check_file_against_string(file_path, comparison_string)
    local normalized_path = blue_prints.normalizePath(file_path)
    local file_content = blue_prints.readFileContents(normalized_path)
    if not file_content then
        return false, "Unable to open file"
    end

    local include_prefixes = {
        '<InputNode', '<OutputNode', '<ConnectionLabelOverride', '<Component', '<From name=', '<To name=', '<Label id='
    }
    local ignore_anywhere = {
        'header="Blueprints" body="Circuit made with Blueprints. &#xA; &#xA; Get it now on the steam workshop!"'
    }

    local file_lines = {}
    for line in file_content:gmatch("[^\r\n]+") do
        local should_ignore = false
        for _, ignore_string in ipairs(ignore_anywhere) do
            if line:match(ignore_string) then
                should_ignore = true
                break
            end
        end

        for _, prefix in ipairs(include_prefixes) do
            if line:match("^%s*" .. prefix) and should_ignore == false then
                table.insert(file_lines, line:match("^%s*(.+)"))
                break
            end
        end
    end

    local comparison_lines = {}
    for line in comparison_string:gmatch("[^\r\n]+") do
        local should_ignore = false
        for _, ignore_string in ipairs(ignore_anywhere) do
            if line:match(ignore_string) then
                should_ignore = true
                break
            end
        end

        for _, prefix in ipairs(include_prefixes) do
            if line:match("^%s*" .. prefix) and should_ignore == false then
                table.insert(comparison_lines, line:match("^%s*(.+)"))
                break
            end
        end
    end

    for _, comparison_line in ipairs(comparison_lines) do
        comparison_line = clean_string_for_comparison(comparison_line)
        local found = false
        for _, file_line in ipairs(file_lines) do
            file_line = clean_string_for_comparison(file_line)
            if file_line == comparison_line then
                found = true
                break
            end
        end
        if not found then
            print("Line not found in file: " .. comparison_line)
            return false, "Line not found in file: " .. comparison_line
        end
    end

    for _, file_line in ipairs(file_lines) do
        file_line = clean_string_for_comparison(file_line)
        local found = false
        for _, comparison_line in ipairs(comparison_lines) do
            comparison_line = clean_string_for_comparison(comparison_line)
            if file_line == comparison_line then
                found = true
                break
            end
        end
        if not found then
            print("Line not found in string: " .. file_line)
            return false, "Line not found in string: " .. file_line
        end
    end

    return true, "All lines found in file"
end

function blue_prints.loading_complete_unit_test(path_to_loaded_file, loaded_circuit_xml)
    local result = check_file_against_string(path_to_loaded_file, loaded_circuit_xml)
    if not result then
        print('‖color:red‖"blueprint that failed its test: "' .. path_to_loaded_file .. '‖end‖')
    end
    return result
end

function blue_prints.unit_test_all_blueprint_files()
    local saved_files = blue_prints.getFiles(blue_prints.save_path)
    local current_delay = 0

    for _, value in pairs(saved_files) do
        if string.match(value, "%.txt$") then
            local filename = value:match("([^/\\]+)$")
            filename = string.gsub(filename, "%.txt$", "")

            Timer.Wait(function () blue_prints.construct_blueprint(filename) end, current_delay)
            current_delay = current_delay + 12000
        end
    end
end
