package com.kia.service;

import java.util.List;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.kia.domain.Member;
import com.kia.mapper.MemberMapper;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class DbUserDetailsService implements UserDetailsService {
	  private final MemberMapper memberMapper;

	    @Override
	    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
	        Member m = memberMapper.selectByLoginId(username);
	        if (m == null) {
	            throw new UsernameNotFoundException("user not found: " + username);
	        }

	        String role = (m.getRole() == null || m.getRole().isBlank()) ? "ROLE_USER" : m.getRole();
	        List<GrantedAuthority> auths = List.of(new SimpleGrantedAuthority(role));

	        boolean enabled = "Y".equalsIgnoreCase(m.getEnabled());
	        boolean accountNonExpired = true;
	        boolean credentialsNonExpired = true;
	        boolean accountNonLocked = true;

	        return org.springframework.security.core.userdetails.User
	                .withUsername(m.getLoginId())
	                .password(m.getPassword())     // BCrypt 해시가 DB에 저장되어 있음
	                .authorities(auths)
	                .disabled(!enabled)
	                .accountExpired(!accountNonExpired)
	                .credentialsExpired(!credentialsNonExpired)
	                .accountLocked(!accountNonLocked)
	                .build();
	    }

}
