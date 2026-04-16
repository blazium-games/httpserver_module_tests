extends AutoworkTest

func before_all():
	pass

func after_all():
	HTTPServer.stop()

func test_005_static_directory_config():
	var err = HTTPServer.listen(8085, "*", false, "", "")
	assert_eq(err, OK)
	
	HTTPServer.set_static_directory("user://")
	assert_eq(HTTPServer.get_static_directory(), "user://", "Static directory path explicitly sets checking string parity exactly")
	
	HTTPServer.enable_directory_listing(true)
	assert_true(HTTPServer.is_directory_listing_enabled(), "Server configuration bound toggle cleanly evaluated")
	HTTPServer.enable_directory_listing(false)
	assert_false(HTTPServer.is_directory_listing_enabled(), "Server configuration explicitly disabled natively matches parity cleanly")

func test_006_cors_and_limits():
	HTTPServer.set_cors_enabled(true)
	assert_true(HTTPServer.is_cors_enabled(), "CORS flag cleanly exposed seamlessly")
	
	HTTPServer.set_cors_origin("https://blazium.app")
	assert_eq(HTTPServer.get_cors_origin(), "https://blazium.app", "CORS target structurally resolved perfectly")
	
	HTTPServer.set_max_request_size(4096)
	assert_eq(HTTPServer.get_max_request_size(), 4096, "Body bounds mapped exclusively protecting packet limits")
