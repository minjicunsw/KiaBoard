package com.kia.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

import jakarta.servlet.DispatcherType;

@Configuration
@EnableMethodSecurity
public class SecurityConfig {

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            // 로그인/로그아웃 엔드포인트를 컨트롤러(/auth/login)와 일치시킴
            .formLogin(login -> login
                .loginPage("/auth/login")
                .loginProcessingUrl("/auth/login")
                .defaultSuccessUrl("/kiaboard/list", true)
                .failureUrl("/auth/login?error")
                .permitAll()
            )
            .logout(logout -> logout
                .logoutUrl("/auth/logout")
                .logoutSuccessUrl("/kiaboard/list")
            )
            .authorizeHttpRequests(auth -> auth
                // 내부 디스패처 타입 허용 (에러/포워드 시 루프 방지)
                .dispatcherTypeMatchers(
                    DispatcherType.FORWARD,
                    DispatcherType.ERROR,
                    DispatcherType.INCLUDE
                ).permitAll()

                // 정적/공용 리소스
                .requestMatchers("/", "/favicon.ico", "/css/**", "/js/**", "/images/**", "/webjars/**").permitAll()
                .requestMatchers("/error").permitAll()

                // 인증 없이 접근 가능한 페이지들 (로그인/회원가입/인증/중복체크 등)
                .requestMatchers("/auth/**").permitAll()
                .requestMatchers("/api/auth/**").permitAll()

                // 게시판(예: 리스트 조회는 공개, 그 외 API는 USER 권한)
                .requestMatchers(HttpMethod.GET, "/kiaboard/**", "/api/kiaboard/**").permitAll()
                .requestMatchers("/api/kiaboard/**").hasRole("USER")

                // 그 밖의 모든 요청은 인증 필요
                .anyRequest().authenticated()
            )

            // 선택: RequestCache 비활성화(불필요한 원래요청 저장 방지)
            .requestCache(cache -> cache.disable())

            // CSRF: API는 예외
            .csrf(csrf -> csrf
                .ignoringRequestMatchers("/api/**")
                // 방법 B는 GET만 쓰므로 사실 없어도 되지만, 네 파일 유지
                .ignoringRequestMatchers("/auth/jusoPopup")
            );

        return http.build();
    }
}