extends AutoworkTest

func _before_all():
	pass

func _after_all():
	HTTPServer.stop()

func _on_post(ctx: HTTPRequestContext, res: HTTPResponse):
	var body = ctx.get_body()
	var headers = ctx.get_headers()
	
	res.set_status(201)
	res.set_body("Echoed: " + body)

func test_003_methods_and_bodies():
	var err = HTTPServer.listen(8083, "*", false, "", "")
	assert_eq(err, OK)
	HTTPServer.register_route("POST", "/submit", Callable(self, "_on_post"))
	
	var http = HTTPRequest.new()
	http.timeout = 5.0
	get_tree().root.add_child(http)
	await wait_process_frames(1)
	
	var custom_headers = ["Content-Type: text/plain", "X-Custom-Env: Blazium"]
	http.request("http://127.0.0.1:8083/submit", custom_headers, HTTPClient.METHOD_POST, "Blazium Engine Rules")
	
	var result = await http.request_completed
	http.queue_free()
	assert_eq(result[1], 201, "Mapped explicit HTTP Methods executing correct callback scopes exclusively correctly.")
	
	var body = result[3].get_string_from_utf8()
	assert_eq(body, "Echoed: Blazium Engine Rules", "Preserved data packets cleanly processing input parameters sequentially safely")
