extends AutoworkTest

var route_hit = false
var route_params = {}
var raw_path_hit = ""

func _before_all():
	pass

func _after_all():
	HTTPServer.stop()

func _on_user_route(ctx: HTTPRequestContext, res: HTTPResponse):
	route_hit = true
	route_params = ctx.get_path_params()
	raw_path_hit = ctx.get_raw_path()
	
	res.set_status(200)
	res.set_body("User Payload Decoded")

func test_002_routing():
	var err = HTTPServer.listen(8082, "*", false, "", "")
	assert_eq(err, OK)
	HTTPServer.register_route("GET", "/user/{id}", Callable(self, "_on_user_route"))
	
	var http = HTTPRequest.new()
	http.timeout = 5.0
	get_tree().root.add_child(http)
	await wait_process_frames(1)
	http.request("http://127.0.0.1:8082/user/9942?debug=true")
	
	var result = await http.request_completed
	http.queue_free()
	
	assert_eq(result[1], 200, "Validates route matching returns standard response HTTP 200 Ok cleanly")
	var body = result[3].get_string_from_utf8()
	
	assert_eq(body, "User Payload Decoded", "Payload natively decodes explicit bounds explicitly")
	assert_true(route_hit, "Route target triggered properly matching nested routing")
	assert_eq(route_params.get("id", ""), "9942", "Regex path boundaries perfectly extracted targeted ID values intelligently.")
	assert_eq(raw_path_hit, "/user/9942?debug=true", "Preserved absolute endpoint limits matching queries exactly")
