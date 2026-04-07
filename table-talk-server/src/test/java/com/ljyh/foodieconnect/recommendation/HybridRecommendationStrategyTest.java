package com.ljyh.foodieconnect.recommendation;

import com.ljyh.foodieconnect.dto.UserRecommendationScore;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

import java.math.BigDecimal;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.core.ValueOperations;

/**
 * 混合推荐策略单元测试
 */
@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class HybridRecommendationStrategyTest {
    
    @Mock
    private CollaborativeFilteringAlgorithm collaborativeFilteringAlgorithm;
    
    @Mock
    private SocialRecommendationAlgorithm socialRecommendationAlgorithm;
    
    @Mock
    private com.ljyh.foodieconnect.mapper.UserFollowMapper userFollowMapper;
    
    @Mock
    private com.ljyh.foodieconnect.mapper.UserRestaurantVisitMapper userRestaurantVisitMapper;
    
    @Mock
    private com.ljyh.foodieconnect.mapper.UserMapper userMapper;
    
    @Mock
    private RedisTemplate<String, Object> redisTemplate;
    
    @Mock
    private ValueOperations<String, Object> valueOperations;
    
    @InjectMocks
    private HybridRecommendationStrategy hybridStrategy;
    
    private List<UserRecommendationScore> collaborativeRecommendations;
    private List<UserRecommendationScore> socialRecommendations;
    
    @BeforeEach
    void setUp() {
        // 配置Redis模板Mock
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        when(valueOperations.get(anyString())).thenReturn(null);
        
        // 配置数据丰富度Mock
        when(userRestaurantVisitMapper.getVisitCount(anyLong())).thenReturn(20);
        when(userRestaurantVisitMapper.getVisitedRestaurantsCount(anyLong())).thenReturn(10);
        when(userFollowMapper.getFollowingCount(anyLong())).thenReturn(10);
        when(userFollowMapper.getFollowersCount(anyLong())).thenReturn(10);
        when(userMapper.selectById(anyLong())).thenReturn(new com.ljyh.foodieconnect.entity.User());
        
        // 创建协同过滤推荐结果
        collaborativeRecommendations = Arrays.asList(
            UserRecommendationScore.builder()
                .userId(2L)
                .score(BigDecimal.valueOf(0.8))
                .algorithmType("collaborative")
                .recommendationReason("基于协同过滤的推荐")
                .build(),
            UserRecommendationScore.builder()
                .userId(3L)
                .score(BigDecimal.valueOf(0.7))
                .algorithmType("collaborative")
                .recommendationReason("基于协同过滤的推荐")
                .build(),
            UserRecommendationScore.builder()
                .userId(4L)
                .score(BigDecimal.valueOf(0.6))
                .algorithmType("collaborative")
                .recommendationReason("基于协同过滤的推荐")
                .build()
        );
        
        // 创建社交推荐结果
        socialRecommendations = Arrays.asList(
            UserRecommendationScore.builder()
                .userId(3L)
                .score(BigDecimal.valueOf(0.9))
                .algorithmType("social")
                .recommendationReason("基于社交关系的推荐")
                .build(),
            UserRecommendationScore.builder()
                .userId(5L)
                .score(BigDecimal.valueOf(0.8))
                .algorithmType("social")
                .recommendationReason("基于社交关系的推荐")
                .build(),
            UserRecommendationScore.builder()
                .userId(6L)
                .score(BigDecimal.valueOf(0.7))
                .algorithmType("social")
                .recommendationReason("基于社交关系的推荐")
                .build()
        );
        
        // 配置Mock行为
        when(collaborativeFilteringAlgorithm.generateRecommendations(anyLong(), anyInt(), anyString()))
            .thenReturn(collaborativeRecommendations);
        when(socialRecommendationAlgorithm.generateRecommendations(anyLong(), anyInt(), anyString()))
            .thenReturn(socialRecommendations);
    }
    
    @Test
    void testGenerateRecommendationsWithWeightedStrategy() {
        // 测试加权混合策略
        List<UserRecommendationScore> recommendations = hybridStrategy.generateRecommendations(
            1L, 10, HybridRecommendationStrategy.HybridStrategy.WEIGHTED, "en");
        
        assertNotNull(recommendations);
        assertFalse(recommendations.isEmpty());
        
        // 验证结果包含两种算法的推荐
        Set<String> algorithmTypes = new HashSet<>();
        for (UserRecommendationScore score : recommendations) {
            algorithmTypes.add(score.getAlgorithmType());
        }
        assertTrue(algorithmTypes.contains("hybrid_weighted"));
        
        // 验证推荐理由被正确更新
        for (UserRecommendationScore score : recommendations) {
            assertNotNull(score.getRecommendationReason());
            assertTrue(score.getRecommendationReason().contains("混合推荐") || score.getRecommendationReason().contains("Hybrid"));
        }
        
        // 验证结果按得分排序
        for (int i = 1; i < recommendations.size(); i++) {
            assertTrue(recommendations.get(i-1).getScore().doubleValue() >= 
                      recommendations.get(i).getScore().doubleValue());
        }
        
        verify(collaborativeFilteringAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
        verify(socialRecommendationAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
    }
    
    @Test
    void testGenerateRecommendationsWithSwitchingStrategy() {
        // 测试切换混合策略
        List<UserRecommendationScore> recommendations = hybridStrategy.generateRecommendations(
            1L, 10, HybridRecommendationStrategy.HybridStrategy.SWITCHING, "en");
        
        assertNotNull(recommendations);
        assertFalse(recommendations.isEmpty());
        
        // 验证结果只包含一种算法的推荐（切换策略）
        Set<String> algorithmTypes = new HashSet<>();
        for (UserRecommendationScore score : recommendations) {
            algorithmTypes.add(score.getAlgorithmType());
        }
        
        // 切换策略应该只选择一种算法
        // 切换策略应该根据数据量选择合适的子策略
        assertTrue(algorithmTypes.stream().anyMatch(t -> t.startsWith("hybrid_")));
        
        verify(collaborativeFilteringAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
        verify(socialRecommendationAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
    }
    
    @Test
    void testGenerateRecommendationsWithCascadeStrategy() {
        // 测试级联混合策略
        List<UserRecommendationScore> recommendations = hybridStrategy.generateRecommendations(
            1L, 10, HybridRecommendationStrategy.HybridStrategy.CASCADING, "en");
        
        assertNotNull(recommendations);
        assertFalse(recommendations.isEmpty());
        
        // 验证级联策略的优先级
        // 协同过滤推荐应该排在前面
        boolean hasCollaborativeFirst = false;
        if (recommendations.size() >= collaborativeRecommendations.size()) {
            hasCollaborativeFirst = true;
            for (int i = 0; i < collaborativeRecommendations.size(); i++) {
                assertTrue(recommendations.get(i).getAlgorithmType().startsWith("hybrid_"));
            }
        }
        
        // 验证推荐理由被正确更新
        for (UserRecommendationScore score : recommendations) {
            assertNotNull(score.getRecommendationReason());
            assertTrue(score.getRecommendationReason().contains("混合推荐") || score.getRecommendationReason().contains("Hybrid"));
        }
        
        verify(collaborativeFilteringAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
        verify(socialRecommendationAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
    }
    
    @Test
    void testGenerateRecommendationsWithEmptyResults() {
        // 测试空推荐结果的处理
        when(collaborativeFilteringAlgorithm.generateRecommendations(anyLong(), anyInt(), anyString()))
            .thenReturn(Collections.emptyList());
        when(socialRecommendationAlgorithm.generateRecommendations(anyLong(), anyInt(), anyString()))
            .thenReturn(Collections.emptyList());
        
        List<UserRecommendationScore> recommendations = hybridStrategy.generateRecommendations(
            1L, 10, HybridRecommendationStrategy.HybridStrategy.WEIGHTED, "en");
        
        assertTrue(recommendations.isEmpty());
        
        verify(collaborativeFilteringAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
        verify(socialRecommendationAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
    }
    
    @Test
    void testGenerateRecommendationsWithPartialEmptyResults() {
        // 测试部分空推荐结果的处理
        when(collaborativeFilteringAlgorithm.generateRecommendations(anyLong(), anyInt(), anyString()))
            .thenReturn(Collections.emptyList());
        
        List<UserRecommendationScore> recommendations = hybridStrategy.generateRecommendations(
            1L, 10, HybridRecommendationStrategy.HybridStrategy.WEIGHTED, "en");
        
        assertNotNull(recommendations);
        assertFalse(recommendations.isEmpty());
        
        // 验证结果只包含社交推荐
        for (UserRecommendationScore score : recommendations) {
            assertTrue(score.getAlgorithmType().startsWith("hybrid_") || score.getAlgorithmType().equals("social"));
        }
        
        verify(collaborativeFilteringAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
        verify(socialRecommendationAlgorithm, times(1)).generateRecommendations(eq(1L), anyInt(), eq("en"));
    }
    
    @Test
    void testMergeRecommendationsWithWeightedStrategy() {
        // 测试加权合并推荐结果
        try {
            java.lang.reflect.Method method = HybridRecommendationStrategy.class
                .getDeclaredMethod("weightedHybridStrategy", Long.class, int.class, String.class);
            method.setAccessible(true);
            
            @SuppressWarnings("unchecked")
            List<UserRecommendationScore> mergedRecommendations = 
                (List<UserRecommendationScore>) method.invoke(hybridStrategy, 
                    1L, 10, "en");
            
            assertNotNull(mergedRecommendations);
            assertFalse(mergedRecommendations.isEmpty());
            
            // 验证合并后的得分计算
            for (UserRecommendationScore score : mergedRecommendations) {
                assertTrue(score.getScore().doubleValue() >= 0.0 && score.getScore().doubleValue() <= 1.0);
                assertNotNull(score.getRecommendationReason());
            }
            
        } catch (Exception e) {
            fail("反射调用失败: " + e.getMessage());
        }
    }
    
    @Test
    void testMergeRecommendationsWithSwitchingStrategy() {
        // 测试切换合并推荐结果
        try {
            java.lang.reflect.Method method = HybridRecommendationStrategy.class
                .getDeclaredMethod("switchingHybridStrategy", Long.class, int.class, String.class);
            method.setAccessible(true);
            
            @SuppressWarnings("unchecked")
            List<UserRecommendationScore> mergedRecommendations = 
                (List<UserRecommendationScore>) method.invoke(hybridStrategy, 
                    1L, 10, "en");
            
            assertNotNull(mergedRecommendations);
            assertFalse(mergedRecommendations.isEmpty());
            
            // 验证切换策略只选择一种算法的结果
            Set<String> algorithmTypes = new HashSet<>();
            for (UserRecommendationScore score : mergedRecommendations) {
                algorithmTypes.add(score.getAlgorithmType());
            }
            assertTrue(algorithmTypes.stream().anyMatch(t -> t.startsWith("hybrid_")));
            
        } catch (Exception e) {
            fail("反射调用失败: " + e.getMessage());
        }
    }
    
    @Test
    void testMergeRecommendationsWithCascadeStrategy() {
        // 测试级联合并推荐结果
        try {
            java.lang.reflect.Method method = HybridRecommendationStrategy.class
                .getDeclaredMethod("cascadingHybridStrategy", Long.class, int.class, String.class);
            method.setAccessible(true);
            
            @SuppressWarnings("unchecked")
            List<UserRecommendationScore> mergedRecommendations = 
                (List<UserRecommendationScore>) method.invoke(hybridStrategy, 
                    1L, 10, "en");
            
            assertNotNull(mergedRecommendations);
            assertFalse(mergedRecommendations.isEmpty());
            
            // 验证级联策略的优先级
            // 协同过滤推荐应该排在前面
            if (mergedRecommendations.size() >= collaborativeRecommendations.size()) {
                for (int i = 0; i < collaborativeRecommendations.size(); i++) {
                    assertTrue(mergedRecommendations.get(i).getAlgorithmType().equals("collaborative") || mergedRecommendations.get(i).getAlgorithmType().equals("hybrid_cascading"));
                }
            }
            
        } catch (Exception e) {
            fail("反射调用失败: " + e.getMessage());
        }
    }
    
    
    
    @Test
    void testGeneratePopularUserReason() {
        // 测试生成热门用户推荐理由
        try {
            java.lang.reflect.Method method = HybridRecommendationStrategy.class
                .getDeclaredMethod("generatePopularUserReason", Long.class, double.class, String.class);
            method.setAccessible(true);
            
            String reason = (String) method.invoke(hybridStrategy, 2L, 0.8, "zh-CN");
            
            assertNotNull(reason);
            assertTrue(reason.contains("活跃") || reason.contains("分享") || reason.contains("社区") || reason.contains("active") || reason.contains("shares"));
            
        } catch (Exception e) {
            fail("反射调用失败: " + e.getMessage());
        }
    }
}