extends AutoworkTest

func _before_all():
	pass

func _after_all():
	HTTPServer.stop()

func _on_sse(ctx, res):
	res.start_sse()

func test_004_sse_streaming():
	var err = HTTPServer.listen(8084, "*", false, "", "")
	assert_eq(err, OK)
	HTTPServer.register_route("GET", "/stream", Callable(self, "_on_sse"))
	
	var tcp = StreamPeerTCP.new()
	err = tcp.connect_to_host("127.0.0.1", 8084)
	assert_eq(err, OK)
	
	var time_passed = 0.0
	while tcp.get_status() == StreamPeerTCP.STATUS_CONNECTING:
		tcp.poll()
		OS.delay_msec(10)
		time_passed += 0.01
		if time_passed > 2.0: break
		
	assert_eq(tcp.get_status(), StreamPeerTCP.STATUS_CONNECTED, "Successfully maintained multiplex socket state waiting streams natively.")
	
	var req = "GET /stream HTTP/1.1\r\nHost: 127.0.0.1\r\n\r\n"
	tcp.put_data(req.to_utf8_buffer())
	
	# Wait for connection to register natively in C++ thread
	OS.delay_msec(100)
	
	var active_connections = HTTPServer.get_active_sse_connections()
	assert_eq(active_connections.size(), 1, "Server isolated precisely 1 target SSE client matching parameters securely")
	
	if active_connections.size() > 0:
		var cid = active_connections[0]
		HTTPServer.send_sse_event(cid, "system_message", "Welcome to Blazium")
		
		var response_data = ""
		time_passed = 0.0
		while time_passed < 2.0:
			tcp.poll()
			var bytes = tcp.get_available_bytes()
			if bytes > 0:
				var chunk = tcp.get_partial_data(bytes)
				if chunk[0] == OK:
					response_data += chunk[1].get_string_from_utf8()
					
				if response_data.contains("event: system_message"):
					break
					
			OS.delay_msec(10)
			time_passed += 0.01
			
		assert_true(response_data.contains("event: system_message"), "Stream event identifiers broadcast successfully via TCP pipelines exactly")
		assert_true(response_data.contains("data: Welcome to Blazium"), "Stream array payloads formatted to standard Server-Sent Event rules conclusively")
		
		HTTPServer.send_sse_data(cid, "Plain Data Chunk")
		time_passed = 0.0
		var raw_data = ""
		while time_passed < 2.0:
			tcp.poll()
			var bytes = tcp.get_available_bytes()
			if bytes > 0:
				var chunk = tcp.get_partial_data(bytes)
				if chunk[0] == OK:
					raw_data += chunk[1].get_string_from_utf8()
				if raw_data.contains("data: Plain Data Chunk"):
					break
			OS.delay_msec(10)
			time_passed += 0.01

		assert_true(raw_data.contains("data: Plain Data Chunk"), "Raw SSE data emitted accurately omitting custom event signatures safely")

		
		HTTPServer.close_sse_connection(cid)
		
	tcp.disconnect_from_host()
