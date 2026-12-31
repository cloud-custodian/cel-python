@conformance
Feature: network_ext
         Conformance tests for IP address extensions in CEL


# ip_type -- Tests for parsing and validating IP addresses

@wip
Scenario: ip_type/parse_ipv4
          Successfully parse a standard IPv4 address

    When CEL expression "string(ip('192.168.0.1'))" is evaluated
    Then value is celpy.celtypes.StringType(source='192.168.0.1')

@wip
Scenario: ip_type/parse_invalid_ipv4
          Fail to parse an invalid IPv4 address

    When CEL expression "ip('192.168.0.1.0')" is evaluated
    Then eval_error is "IP Address '192.168.0.1.0' parse error during conversion from string"

@wip
Scenario: ip_type/is_ip_valid_ipv4
          isIP returns true for valid IPv4

    When CEL expression "isIP('192.168.0.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ip_type/is_ip_invalid_ipv4
          isIP returns false for invalid IPv4

    When CEL expression "isIP('192.168.0.1.0')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ip_type/ip_is_canonical_valid_ipv4
          ip.isCanonical returns true for valid IPv4

    When CEL expression "ip.isCanonical('127.0.0.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ip_type/ip_is_canonical_invalid_ipv4
          ip.isCanonical errors on invalid address string

    When CEL expression "ip.isCanonical('127.0.0.1.0')" is evaluated
    Then eval_error is "IP Address '127.0.0.1.0' parse error during conversion from string"

@wip
Scenario: ip_type/ip_is_canonical_non_canonical_ipv6
          IPv6 with uppercase letters is not canonical

    When CEL expression "ip.isCanonical('2001:DB8::68')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ip_type/parse_ipv6

    When CEL expression "string(ip('2001:db8::68'))" is evaluated
    Then value is celpy.celtypes.StringType(source='2001:db8::68')

@wip
Scenario: ip_type/parse_invalid_ipv6

    When CEL expression "ip('2001:db8:::68')" is evaluated
    Then eval_error is "IP Address '2001:db8:::68' parse error"

@wip
Scenario: ip_type/parse_invalid_ipv6_with_zone

    When CEL expression "ip('fe80::1%en0')" is evaluated
    Then eval_error is 'IP Address with zone value is not allowed'

@wip
Scenario: ip_type/parse_invalid_ipv4_in_ipv6

    When CEL expression "ip('::ffff:192.168.0.1')" is evaluated
    Then eval_error is 'IPv4-mapped IPv6 address is not allowed'

@wip
Scenario: ip_type/ip_to_string
          Converting an IP address back to a string

    When CEL expression "string(ip('192.168.0.1'))" is evaluated
    Then value is celpy.celtypes.StringType(source='192.168.0.1')

@wip
Scenario: ip_type/ip_type
          Check the type of the IP object

    When CEL expression "type(ip('192.168.0.1')) == net.IP" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ip_type/is_ip_cidr_compile_error
          isIP should not accept a CIDR type

    When CEL expression "isIP(cidr('192.168.0.0/24'))" is evaluated
    Then eval_error is "found no matching overload for 'isIP' applied to '(net.CIDR)'"


# ipv4 -- Tests for properties and methods of IPv4 addresses

@wip
Scenario: ipv4/ipv4_family

    When CEL expression "ip('192.168.0.1').family()" is evaluated
    Then value is celpy.celtypes.IntType(source=4)

@wip
Scenario: ipv4/ipv4_is_unspecified_true

    When CEL expression "ip('0.0.0.0').isUnspecified()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/ipv4_is_unspecified_false

    When CEL expression "ip('127.0.0.1').isUnspecified()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/ipv4_is_loopback_true

    When CEL expression "ip('127.0.0.1').isLoopback()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/ipv4_is_loopback_false

    When CEL expression "ip('1.2.3.4').isLoopback()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/ipv4_is_global_unicast_true

    When CEL expression "ip('192.168.0.1').isGlobalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/ipv4_is_global_unicast_false

    When CEL expression "ip('255.255.255.255').isGlobalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/is_link_local_multicast_true

    When CEL expression "ip('224.0.0.1').isLinkLocalMulticast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/is_link_local_multicast_false

    When CEL expression "ip('224.0.1.1').isLinkLocalMulticast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/is_link_local_unicast_true

    When CEL expression "ip('169.254.169.254').isLinkLocalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/is_link_local_unicast_false

    When CEL expression "ip('192.168.0.1').isLinkLocalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/ipv4_equals

    When CEL expression "ip('127.0.0.1') == ip('127.0.0.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv4/ipv4_not_equals

    When CEL expression "ip('127.0.0.1') == ip('10.0.0.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv4/invalid_ipv4_equals_ipv6

    When CEL expression "ip('::ffff:c0a8:1') == ip('192.168.0.1')" is evaluated
    Then eval_error is 'IPv4-mapped IPv6 address is not allowed'

@wip
Scenario: ipv4/ipv4_not_equals_ipv6

    When CEL expression "ip('192.168.0.1') == ip('2001:db8::1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)


# ipv6 -- Tests for properties and methods of IPv6 addresses

@wip
Scenario: ipv6/family

    When CEL expression "ip('2001:db8::68').family()" is evaluated
    Then value is celpy.celtypes.IntType(source=6)

@wip
Scenario: ipv6/is_unspecified_true

    When CEL expression "ip('::').isUnspecified()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/is_loopback_true

    When CEL expression "ip('::1').isLoopback()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/is_global_unicast_true

    When CEL expression "ip('2001:db8::abcd').isGlobalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/is_global_unicast_false

    When CEL expression "ip('ff00::1').isGlobalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv6/is_link_local_multicast_true

    When CEL expression "ip('ff02::1').isLinkLocalMulticast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/is_link_local_multicast_false

    When CEL expression "ip('fd00::1').isLinkLocalMulticast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv6/is_link_local_unicast_true

    When CEL expression "ip('fe80::1').isLinkLocalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/is_link_local_unicast_false

    When CEL expression "ip('fd80::1').isLinkLocalUnicast()" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: ipv6/ipv6_equals

    When CEL expression "ip('2001:db8::1') == ip('2001:DB8::1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: ipv6/ipv6_not_equals

    When CEL expression "ip('::') == ip('::ffff')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)


# cidr -- Tests for CIDR parsing and range checking

@wip
Scenario: cidr/parse_cidr_ipv4

    When CEL expression "type(cidr('192.168.0.0/24')) == net.CIDR" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/parse_invalid_cidr_ipv4

    When CEL expression "cidr('192.168.0.0/')" is evaluated
    Then eval_error is 'network address parse error during conversion from string'

@wip
Scenario: cidr/parse_invalid_cidr_with_zone

    When CEL expression "cidr('fe80::1%en0/24')" is evaluated
    Then eval_error is 'CIDR with zone value is not allowed'

@wip
Scenario: cidr/parse_invalid_cidr_ipv4_in_ipv6

    When CEL expression "cidr('::ffff:192.168.0.1/24')" is evaluated
    Then eval_error is 'IPv4-mapped IPv6 address is not allowed'

@wip
Scenario: cidr/cidr_equals

    When CEL expression "cidr('127.0.0.1/24') == cidr('127.0.0.1/24')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_not_equals

    When CEL expression "cidr('192.0.0.1/32') == cidr('10.0.0.1/8')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_not_equals_ipv4_ipv6

    When CEL expression "cidr('2001:db8::/32') == cidr('10.0.0.1/32')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_contains_ip_ipv4_object

    When CEL expression "cidr('192.168.0.0/24').containsIP(ip('192.168.0.1'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_does_not_contain_ip_ipv4_object

    When CEL expression "cidr('192.168.0.0/24').containsIP(ip('192.168.1.1'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_contains_ip_ipv4_string

    When CEL expression "cidr('192.168.0.0/24').containsIP('192.168.0.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_does_not_contain_ip_ipv4_string

    When CEL expression "cidr('192.168.0.0/24').containsIP('192.168.1.1')" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_contains_cidr_ipv4_object

    When CEL expression "cidr('192.168.0.0/24').containsCIDR(cidr('192.168.0.0/25'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_contains_cidr_ipv4_object_32

    When CEL expression "cidr('192.168.0.0/24').containsCIDR(cidr('192.168.0.1/32'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_not_contains_cidr_ipv4_object

    When CEL expression "cidr('192.168.0.0/24').containsCIDR(cidr('192.168.0.0/23'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_contains_cidr_ipv4_string

    When CEL expression "cidr('192.168.0.0/24').containsCIDR('192.168.0.0/25')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_contains_cidr

    When CEL expression "cidr('10.0.0.0/8').containsCIDR(cidr('10.0.0.0/8'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_contains_cidr_ipv4_exact

    When CEL expression "cidr('10.0.0.0/8').containsCIDR('10.0.0.0/8')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_ipv6_not_contains_ip_ipv4_object

    When CEL expression "cidr('2001:db8::/32').containsIP(ip('192.168.1.1'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_ipv4_not_contains_ip_ipv6_object

    When CEL expression "cidr('192.168.1.1/32').containsIP(ip('2001:db8::1'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=False)

@wip
Scenario: cidr/cidr_get_ip_ipv4

    When CEL expression "cidr('192.168.0.0/24').ip() == ip('192.168.0.0')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_masked_ipv4

    When CEL expression "cidr('192.168.0.1/24').masked() == cidr('192.168.0.0/24')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_prefix_length_ipv4

    When CEL expression "cidr('192.168.0.0/24').prefixLength()" is evaluated
    Then value is celpy.celtypes.IntType(source=24)

@wip
Scenario: cidr/parse_cidr_ipv6

    When CEL expression "string(cidr('2001:db8::/32'))" is evaluated
    Then value is celpy.celtypes.StringType(source='2001:db8::/32')

@wip
Scenario: cidr/cidr_contains_ip_ipv6_object

    When CEL expression "cidr('2001:db8::/32').containsIP(ip('2001:db8::1'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_contains_cidr_ipv6_object

    When CEL expression "cidr('2001:db8::/32').containsCIDR(cidr('2001:db8::/33'))" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_get_ip_ipv6

    When CEL expression "cidr('2001:db8::/32').ip() == ip('2001:db8::')" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: cidr/cidr_prefix_length_ipv6

    When CEL expression "cidr('2001:db8::/32').prefixLength()" is evaluated
    Then value is celpy.celtypes.IntType(source=32)

@wip
Scenario: cidr/cidr_to_string
          Converting a CIDR back to a string

    When CEL expression "string(cidr('192.168.0.0/24'))" is evaluated
    Then value is celpy.celtypes.StringType(source='192.168.0.0/24')

@wip
Scenario: cidr/cidr_type
          Check the type of the CIDR object

    When CEL expression "type(cidr('192.168.0.0/24')) == net.CIDR" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

