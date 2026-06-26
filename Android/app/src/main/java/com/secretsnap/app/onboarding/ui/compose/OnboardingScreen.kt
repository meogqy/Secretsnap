/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.onboarding.ui.compose

import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.secretsnap.app.R
import com.secretsnap.app.auth.ui.compose.AuthBackground
import com.secretsnap.app.ui.theme.AppTheme
import com.secretsnap.app.ui.theme.seed
import kotlinx.coroutines.launch

private data class OnboardingSlideData(
    @DrawableRes val heroRes: Int,
    @StringRes val titleRes: Int,
    val bulletRes: List<Int>,
)

private val onboardingSlides = listOf(
    OnboardingSlideData(
        heroRes = R.drawable.intro_panel_1,
        titleRes = R.string.onboarding_slide1_title,
        bulletRes = listOf(
            R.string.onboarding_slide1_bullet1,
            R.string.onboarding_slide1_bullet2,
            R.string.onboarding_slide1_bullet3,
        ),
    ),
    OnboardingSlideData(
        heroRes = R.drawable.intro_panel_2,
        titleRes = R.string.onboarding_slide2_title,
        bulletRes = listOf(
            R.string.onboarding_slide2_bullet1,
            R.string.onboarding_slide2_bullet2,
            R.string.onboarding_slide2_bullet3,
        ),
    ),
    OnboardingSlideData(
        heroRes = R.drawable.intro_panel_3,
        titleRes = R.string.onboarding_slide3_title,
        bulletRes = listOf(
            R.string.onboarding_slide3_bullet1,
            R.string.onboarding_slide3_bullet2,
            R.string.onboarding_slide3_bullet3,
        ),
    ),
    OnboardingSlideData(
        heroRes = R.drawable.intro_panel_4,
        titleRes = R.string.onboarding_slide4_title,
        bulletRes = listOf(
            R.string.onboarding_slide4_bullet1,
            R.string.onboarding_slide4_bullet2,
            R.string.onboarding_slide4_bullet3,
        ),
    ),
    OnboardingSlideData(
        heroRes = R.drawable.intro_panel_5,
        titleRes = R.string.onboarding_slide5_title,
        bulletRes = listOf(
            R.string.onboarding_slide5_bullet1,
            R.string.onboarding_slide5_bullet2,
            R.string.onboarding_slide5_bullet3,
        ),
    ),
)

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun OnboardingScreen(
    onSkip: () -> Unit,
    onFinish: () -> Unit,
) {
    val pagerState = rememberPagerState(pageCount = { onboardingSlides.size })
    val scope = rememberCoroutineScope()
    val isLastPage = pagerState.currentPage == onboardingSlides.lastIndex

    AppTheme {
        AuthBackground {
            Column(modifier = Modifier.fillMaxSize()) {
                HorizontalPager(
                    state = pagerState,
                    modifier = Modifier.weight(1f),
                ) { page ->
                    OnboardingSlidePage(slide = onboardingSlides[page])
                }

                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    TextButton(onClick = onSkip) {
                        Text(
                            text = stringResource(R.string.onboarding_skip_plain),
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }

                    Row(
                        modifier = Modifier.weight(1f),
                        horizontalArrangement = Arrangement.Center,
                    ) {
                        repeat(onboardingSlides.size) { index ->
                            val selected = pagerState.currentPage == index
                            Box(
                                modifier = Modifier
                                    .padding(horizontal = 4.dp)
                                    .height(8.dp)
                                    .width(if (selected) 22.dp else 8.dp)
                                    .clip(CircleShape)
                                    .background(
                                        if (selected) {
                                            MaterialTheme.colorScheme.primary
                                        } else {
                                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.15f)
                                        }
                                    )
                            )
                        }
                    }

                    Button(
                        onClick = {
                            if (isLastPage) {
                                onFinish()
                            } else {
                                scope.launch {
                                    pagerState.animateScrollToPage(pagerState.currentPage + 1)
                                }
                            }
                        },
                        shape = RoundedCornerShape(12.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = MaterialTheme.colorScheme.primary,
                        ),
                    ) {
                        Text(
                            text = stringResource(
                                if (isLastPage) R.string.onboarding_finish else R.string.onboarding_next
                            ),
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun OnboardingSlidePage(slide: OnboardingSlideData) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 32.dp, vertical = 48.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Image(
            painter = painterResource(slide.heroRes),
            contentDescription = null,
            modifier = Modifier
                .fillMaxWidth()
                .height(240.dp)
                .clip(RoundedCornerShape(16.dp)),
            contentScale = ContentScale.Fit,
        )

        Spacer(modifier = Modifier.height(24.dp))

        Text(
            text = stringResource(slide.titleRes),
            style = MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Bold,
            textAlign = TextAlign.Center,
        )

        Spacer(modifier = Modifier.height(16.dp))

        Column(
            verticalArrangement = Arrangement.spacedBy(10.dp),
            modifier = Modifier.fillMaxWidth(),
        ) {
            slide.bulletRes.forEach { bulletRes ->
                OnboardingBullet(text = stringResource(bulletRes))
            }
        }
    }
}

@Composable
private fun OnboardingBullet(text: String) {
    val cleaned = text.trim().removePrefix("·").removePrefix("•").trim()
    Row(
        verticalAlignment = Alignment.Top,
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Box(
            modifier = Modifier
                .padding(top = 6.dp)
                .size(8.dp)
                .clip(CircleShape)
                .background(
                    Brush.radialGradient(
                        colors = listOf(seed, MaterialTheme.colorScheme.primary)
                    )
                )
        )
        Text(
            text = cleaned,
            style = MaterialTheme.typography.bodyLarge,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
}
