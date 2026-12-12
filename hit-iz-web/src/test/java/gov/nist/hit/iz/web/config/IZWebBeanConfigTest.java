package gov.nist.hit.iz.web.config;

import static org.junit.Assert.assertArrayEquals;
import static org.junit.Assert.assertFalse;

import org.junit.Test;
import org.springframework.beans.factory.support.DefaultListableBeanFactory;
import org.springframework.beans.factory.support.RootBeanDefinition;
import org.springframework.context.annotation.ConfigurationClassPostProcessor;

import gov.nist.hit.core.hl7v2.service.impl.HL7V2ResourceLoaderImpl;
import gov.nist.hit.core.service.ResourceLoader;

/**
 * The hl7v2 controllers of the framework (HL7V2TestContextController,
 * CBManagementController, HL7V2CFManagementController) inject the resource
 * loader as HL7V2ResourceLoaderImpl. When one of them is created before the
 * loader, Spring has no instance to look at and matches the injection point
 * against the return type declared on the @Bean method. That is the state this
 * test builds: the configuration is registered and nothing is instantiated.
 */
public class IZWebBeanConfigTest {

	private DefaultListableBeanFactory registerConfigOnly() {
		DefaultListableBeanFactory factory = new DefaultListableBeanFactory();
		factory.registerBeanDefinition("izWebBeanConfig", new RootBeanDefinition(IZWebBeanConfig.class));
		new ConfigurationClassPostProcessor().postProcessBeanDefinitionRegistry(factory);
		return factory;
	}

	@Test
	public void resourceLoaderMatchesItsConcreteClassBeforeItIsCreated() {
		DefaultListableBeanFactory factory = registerConfigOnly();
		assertFalse(factory.containsSingleton("resourceLoader"));
		assertArrayEquals(new String[] { "resourceLoader" },
				factory.getBeanNamesForType(HL7V2ResourceLoaderImpl.class, true, false));
		assertFalse("the lookup must not have created the bean", factory.containsSingleton("resourceLoader"));
	}

	@Test
	public void resourceLoaderStillMatchesTheAbstractType() {
		DefaultListableBeanFactory factory = registerConfigOnly();
		assertArrayEquals(new String[] { "resourceLoader" },
				factory.getBeanNamesForType(ResourceLoader.class, true, false));
	}

}
