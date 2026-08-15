extends AutoworkTest

func _before_all():
	pass

func _after_all():
	HTTPServer.stop()

func test_001_lifecycle():
	assert_false(HTTPServer.is_listening(), "Server must start explicitly uninitialized")
	
	var err = HTTPServer.listen(8081, "*", false, "", "")
	assert_eq(err, OK, "Socket binds exactly onto defined TCP ports mapping seamlessly")
	
	assert_true(HTTPServer.is_listening(), "Server state activates matching listen triggers")
	assert_eq(HTTPServer.get_port(), 8081, "Extracts configuration maps correctly internally.")
	
	HTTPServer.stop()
	assert_false(HTTPServer.is_listening(), "Socket disconnections properly revert tracking natively")
