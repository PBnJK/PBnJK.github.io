local t = require("template")
local util = require("util")

local lfs = require("lfs")

local function retrieve_all_ratings()
	local dir = "_ratings/"
	local ratings = {}

	for entry in lfs.dir(dir) do
		-- Ignore self and previous directory
		if entry == "." or entry == ".." then
			goto continue
		end

		local file = dir .. "/" .. entry
		local attr = lfs.attributes(file)
		assert(type(attr) == "table", "Could not retrieve attributes for file at: " .. file)

		-- Ignore directories
		if attr.mode == "directory" then
			goto continue
		end

		-- Ignore non-lua files
		local ext = util.get_extension(entry)
		if ext ~= ".lua" then
			goto continue
		end

		-- Execute file
		local executable = assert(loadfile(file))
		local rating = tostring(executable())

		ratings[#ratings+1] = rating

		::continue::
	end

	return t.div(ratings)
end

function t.Rating()
	return t.Document({

	})
end

function t.RatingPage(title, wishlist)
	local ratings = retrieve_all_ratings()

	return t.Document({
		lang = "en",
		t.head({
			t.meta({ charset = "UTF-8" }),
			t.meta({ name = "viewport", content = "width=device-width, initial-scale=1" }),
			t.title("pedrob's ratings"),
			t.EmbedRootCSS(),
			t.link({ href = "/css/blog.css", rel = "stylesheet" }),
			t.script({ src = "/js/script.js" }),
			t.link({
				rel = "icon",
				href = "/assets/favicon.ico",
				type = "image/x-icon",
			}),
		}),
		t.body({
			t.div["#wrapper"]({
				t.Header(),
				t.article({
					t.header["#article-header"]({
						t.h1(title),
					}),
					t.main({
						t.ColorSchemeToggle(),
						wishlist,
						ratings,
					}),
				}),
				t.Footer(),
			}),
		}),
	})
end

return t
